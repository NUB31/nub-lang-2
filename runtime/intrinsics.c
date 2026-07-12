typedef unsigned char u8;
typedef unsigned short u16;
typedef unsigned int u32;
typedef unsigned long long u64;

typedef signed char i8;
typedef signed short i16;
typedef signed int i32;
typedef signed long long i64;

typedef float f32;
typedef double f64;

typedef u64 usize;

typedef struct {
    usize length;
    char *chars;
} string;

#define STDOUT 1
#define STDERR 2

#define SYS_WRITE 1

void *_runtime_syscall_0(void *num);
void *_runtime_syscall_1(void *num, void *arg1);
void *_runtime_syscall_2(void *num, void *arg1, void *arg2);
void *_runtime_syscall_3(void *num, void *arg1, void *arg2, void *arg3);
void *_runtime_syscall_4(void *num, void *arg1, void *arg2, void *arg3, void *arg4);
void *_runtime_syscall_5(void *num, void *arg1, void *arg2, void *arg3, void *arg4, void *arg5);

#define syscall_0(num) _runtime_syscall_0((void*)(u64)(num))
#define syscall_1(num, arg1) _runtime_syscall_1((void*)(u64)(num), (void*)(u64)(arg1))
#define syscall_2(num, arg1, arg2) _runtime_syscall_2((void*)(u64)(num), (void*)(u64)(arg1), (void*)(u64)(arg2))
#define syscall_3(num, arg1, arg2, arg3) _runtime_syscall_3((void*)(u64)(num), (void*)(u64)(arg1), (void*)(u64)(arg2), (void*)(u64)(arg3))
#define syscall_4(num, arg1, arg2, arg3, arg4) _runtime_syscall_4((void*)(u64)(num), (void*)(u64)(arg1), (void*)(u64)(arg2), (void*)(u64)(arg3), (void*)(u64)(arg4))
#define syscall_5(num, arg1, arg2, arg3, arg4, arg5) _runtime_syscall_5((void*)(u64)(num), (void*)(u64)(arg1), (void*)(u64)(arg2), (void*)(u64)(arg3), (void*)(u64)(arg4), (void*)(u64)(arg5))

static void string_reverse(char buf[], usize length) {
    usize l = 0;
    usize r = length - 1;

    while (l < r) {
        char current = buf[l];
        buf[l] = buf[r];
        buf[r] = current;
        l++;
        r--;
    }
}

#define U64_TO_STRING_BUFFER_LENGTH 20

static usize u64_to_string(u64 value, char buf[]) {
    usize length = 0;

    do {
        buf[length++] = (char)(value % 10) + '0';
        value /= 10;
    } while (value > 0);

    string_reverse(buf, length);

    return length;
}

#define I64_TO_STRING_BUFFER_LENGTH 20

static usize i64_to_string(i64 value, char buf[]) {
    usize length = 0;

    bool sign = value < 0;
    if (sign) {
        value = -value;
    }

    do {
        buf[length++] = (char)(value % 10) + '0';
        value /= 10;
    } while (value > 0);

    if (sign) {
        buf[length++] = '-';
    }

    string_reverse(buf, length);

    return length;
}

void _runtime_print_string(string value) {
    syscall_3(SYS_WRITE, STDOUT, value.chars, value.length);
}

void _runtime_print_bool(bool value) {
    syscall_3(SYS_WRITE, STDOUT, value ? "true" : "false", value ? 4 : 5);
}

void _runtime_print_u64(u64 value) {
    char buf[U64_TO_STRING_BUFFER_LENGTH];
    usize length = u64_to_string(value, buf);
    syscall_3(SYS_WRITE, STDOUT, buf, length);
}

void _runtime_print_u32(u32 value) {
    _runtime_print_u64((u64)value);
}

void _runtime_print_u16(u16 value) {
    _runtime_print_u64((u64)value);
}

void _runtime_print_u8(u8 value) {
    _runtime_print_u64((u64)value);
}

void _runtime_print_i64(i64 value) {
    char buf[I64_TO_STRING_BUFFER_LENGTH];
    usize length = i64_to_string(value, buf);
    syscall_3(SYS_WRITE, STDOUT, buf, length);
}

void _runtime_print_i32(i32 value) {
    _runtime_print_i64((i64)value);
}

void _runtime_print_i16(i16 value) {
    _runtime_print_i64((i64)value);
}

void _runtime_print_i8(i8 value) {
    _runtime_print_i64((i64)value);
}

static u64 pow_u64(u64 power, u64 exponent) {
    u64 number = 1;

    for (usize i = 0; i < exponent; ++i) {
        number *= power;
    }

    return number;
}

#define FLOAT_PRECISION 4

void _runtime_print_f32(f32 value) {
     i32 decimal = (i32)value;
     i32 fractional = (i32)((value - (f32)decimal) * (f32)(pow_u64(10, FLOAT_PRECISION)));

     _runtime_print_i32(decimal);
     _runtime_print_string((string){ 1, "." });
     _runtime_print_i32(fractional);
}

void _runtime_print_f64(f64 value) {
}
