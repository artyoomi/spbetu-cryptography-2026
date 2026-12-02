#define _GNU_SOURCE

#include <stdio.h>
#include <stdint.h>
#include <assert.h>
#include <stdbool.h>
#include <string.h>
#include <stdlib.h>


#define S_BOX_H 4
#define S_BOX_W 4

#define MAX_BLOCK_SIZE 256

static const uint8_t s_box[S_BOX_H][S_BOX_W] = {
	{ 0x0, 0x1, 0x2, 0x3 },
	{ 0x4, 0x5, 0x6, 0x7 },
	{ 0x8, 0x9, 0xA, 0xB },
	{ 0xC, 0xD, 0xE, 0xF }
};

static bool is_hex(char c)
{
	return (c - '0' >= 0 && '9' - c >= 0 ||
		c - 'a' >= 0 && 'f' - c >= 0 ||
		c - 'A' >= 0 && 'F' - c >= 0);
}

static int to_hex(char c, uint8_t *buffer)
{
	switch (c) {
	case '0':
		*buffer = 0x0;
		break;
	case '1':
		*buffer = 0x1;
		break;
	case '2':
		*buffer = 0x2;
		break;
	case '3':
		*buffer = 0x3;
		break;
	case '4':
		*buffer = 0x4;
		break;
	case '5':
		*buffer = 0x5;
		break;
	case '6':
		*buffer = 0x6;
		break;
	case '7':
		*buffer = 0x7;
		break;
	case '8':
		*buffer = 0x8;
		break;
	case '9':
		*buffer = 0x9;
		break;
	case 'a':
		*buffer = 0xa;
		break;
	case 'b':
		*buffer = 0xb;
		break;
	case 'c':
		*buffer = 0xc;
		break;
	case 'd':
		*buffer = 0xd;
		break;
	case 'e':
		*buffer = 0xe;
		break;
	case 'f':
		*buffer = 0xf;
		break;
	case 'A':
		*buffer = 0xA;
		break;
	case 'B':
		*buffer = 0xB;
		break;
	case 'C':
		*buffer = 0xC;
		break;
	case 'D':
		*buffer = 0xD;
		break;
	case 'E':
		*buffer = 0xE;
		break;
	case 'F':
		*buffer = 0xF;
		break;
	default:
		return -1;
	}
	return 0;
}

static int transform(uint8_t *buffer, size_t buffer_size)
{
	size_t i = 0, j = 0;
	for (size_t k = 0; k < buffer_size; ++k) {
		i = (buffer[k] & 0b11000000) >> 6;
		j = (buffer[k] & 0b00000011);
		buffer[k] = s_box[i][j];
	}
	return 0;
}

uint8_t gf_mul(uint8_t a, uint8_t b)
{
	// Amount of bits in byte
	const size_t byte_bits = 8;
	// Maximal degree of product of two bytes (x^7 * x^7 = x^14)
	const size_t max_degree = 14;

	uint16_t product = 0;

	for (int i = 0; i < byte_bits; ++i) {
		if ((b & (1U << i)) != 0) {
			product ^= (uint16_t)a << i;
		}
	}

	for (int degree = max_degree; degree >= byte_bits; --degree) {
		if ((product & (1U << degree)) != 0) {
			product ^= 0x1C3U << (degree - byte_bits);
		}
	}

	return (uint8_t)product;
}

void swap(uint8_t *a, uint8_t *b)
{
	int tmp;
	tmp = *a;
	*a = *b;
	*b = tmp;
}

// If shift is positive, it is right shift, else left
static int cycle_shift(uint8_t *buffer, size_t buffer_size, int shift)
{
	assert(buffer_size != 0 && buffer != NULL);
	// Normalize `shift`
	if (shift > 0) {
		shift = shift % buffer_size;
	} else {
		shift = (buffer_size - (size_t)(-(long)shift) % buffer_size) % buffer_size;
	}

	if (shift == 0) {
		return 0;
	}

	uint8_t *tmp = malloc(shift * sizeof(uint8_t));
	if (!tmp) return -1;

	// Every right shift just moves last `shift` elements to beginning of
	// buffer and the first `buffer_size - shift` elements at the end of it.
	// So we save last `shift` elements, shift first `buffer_size - shift`
	// elements right on `shift` and place saved elements at the beginning.
	memcpy(tmp, buffer + buffer_size - shift, shift);
	memmove(buffer + shift, buffer, buffer_size - shift);
	memcpy(buffer, tmp, shift);

	free(tmp);
	return 0;
}

static int round_const(uint8_t *buffer, size_t buffer_size)
{
	assert(buffer_size == 16);

	static uint8_t coefs[] = {
		0x01, 0x94, 0x20, 0x85, 0x10, 0xC2, 0xC0, 0x01,
		0xFB, 0x01, 0xC0, 0xC2, 0x10, 0x85, 0x20, 0x94,
	};
	assert(sizeof(coefs) / sizeof(coefs[0]) == 16);

	for (size_t i = 0; i < buffer_size; ++i) {
		uint8_t sum = 0;
		for (size_t j = 0; j < buffer_size; ++j) {
			sum ^= gf_mul(buffer[j], coefs[j]);
		}

		cycle_shift(buffer, buffer_size, -1);
		buffer[buffer_size - 1] = sum;
	}

	return 0;
}

static void print_hex(const uint8_t *buffer, size_t size)
{
	for (size_t i = 0; i < size; ++i) {
		printf("%s%02X", i == 0 ? "" : " ", (unsigned int)buffer[i]);
	}
	putchar('\n');
}

int main(int argc, char* argv[])
{
	uint8_t buffer[MAX_BLOCK_SIZE];
	size_t buffer_size = 0;
	int high = -1;
	int c;

	while ((c = getchar()) != EOF && c != '\n') {
		if (high < 0 && (c == ' ' || c == '\t' || c == '\r')) {
			continue;
		}

		uint8_t digit;
		if (to_hex((char)c, &digit) != 0) {
			fprintf(stderr, "Expected two hex digits per byte\n");
			return 1;
		}

		if (high < 0) {
			high = digit;
			continue;
		}

		if (buffer_size == MAX_BLOCK_SIZE) {
			fprintf(stderr, "Input exceeds %d bytes\n", MAX_BLOCK_SIZE);
			return 1;
		}

		buffer[buffer_size++] = (uint8_t)((high << 4) | digit);
		high = -1;
	}

	if (ferror(stdin)) {
		perror("stdin");
		return 1;
	}

	if (high >= 0 || buffer_size == 0) {
		fprintf(stderr, "Enter at least one complete hex byte\n");
		return 1;
	}

	printf("Input:  ");
	print_hex(buffer, buffer_size);

	if (argc == 2 && !strcmp(argv[1], "round_const")) {
		round_const(buffer, buffer_size);
		printf("Output: ");
		print_hex(buffer, buffer_size);
		return 0;
	}

	if (transform(buffer, buffer_size) != 0) {
		fprintf(stderr, "Error at transform func\n");
		return 1;
	}

	printf("Output: ");
	print_hex(buffer, buffer_size);

	return 0;
}
