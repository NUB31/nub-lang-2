package main

import "core:fmt"

main :: proc() {
    start: Block
    start.terminator = i_jmp("second")

    second: Block
    append(&second.instructions, i_print(o_u64(123)))
    second.terminator = i_jeq(o_bool(true), "if_true", "if_false")

    if_true: Block
    append(&if_true.instructions, i_print(o_bool(true)))
    if_true.terminator = i_ret()

    if_false: Block
    append(&if_false.instructions, i_print(o_bool(false)))
    if_false.terminator = i_ret()

    main: Func
    main.blocks["start"] = start
    main.blocks["second"] = second
    main.blocks["if_true"] = if_true
    main.blocks["if_false"] = if_false

    program: Program
    program.funcs["main"] = main

    eval_prog(&program)
}

// AI GENERATED TESTS

// run_tests :: proc() {
//     test_arithmetic()
//     test_neg()
//     test_floats()
//     test_bitwise()
//     test_shifts()
//     test_comparisons()
//     test_pythagoras()
//     test_wide_types()
// }

// run :: proc(instrs: [dynamic]Instr) {
//     env: Env
//     for instr in instrs {
//         eval(&env, instr)
//     }
// }

// // (2 + 3) * 4 - 5, then div and mod by 4.
// // Prints: 15, 3, 3
// test_arithmetic :: proc() {
//     fmt.println("=== arithmetic (u32) ===")
//     instrs: [dynamic]Instr

//     a := o_tmp("a", .U32)                              // 5
//     append(&instrs, i_add(a, o_u32(2), o_u32(3)))
//     b := o_tmp("b", .U32)                              // 20
//     append(&instrs, i_mul(b, a, o_u32(4)))
//     c := o_tmp("c", .U32)                              // 15
//     append(&instrs, i_sub(c, b, o_u32(5)))
//     d := o_tmp("d", .U32)                              // 3
//     append(&instrs, i_div(d, c, o_u32(4)))
//     e := o_tmp("e", .U32)                              // 3
//     append(&instrs, i_mod(e, c, o_u32(4)))

//     append(&instrs, i_print(c))
//     append(&instrs, i_print(d))
//     append(&instrs, i_print(e))
//     run(instrs)
// }

// // -(10) + 3 on i32.
// // Prints: -10, -7
// test_neg :: proc() {
//     fmt.println("=== neg (i32) ===")
//     instrs: [dynamic]Instr

//     a := o_tmp("a", .I32)                              // -10
//     append(&instrs, i_neg(a, o_i32(10)))
//     b := o_tmp("b", .I32)                              // -7
//     append(&instrs, i_add(b, a, o_i32(3)))

//     append(&instrs, i_print(a))
//     append(&instrs, i_print(b))
//     run(instrs)
// }

// // Circle area for r=5: pi * r * r ≈ 78.54  (f64)
// // Prints: 25.0, 78.53975
// test_floats :: proc() {
//     fmt.println("=== floats (f64) ===")
//     instrs: [dynamic]Instr

//     r2 := o_tmp("r2", .F64)                            // 25.0
//     append(&instrs, i_mul(r2, o_f64(5.0), o_f64(5.0)))
//     area := o_tmp("area", .F64)                        // ~78.54
//     append(&instrs, i_mul(area, o_f64(3.14159), r2))

//     append(&instrs, i_print(r2))
//     append(&instrs, i_print(area))
//     run(instrs)
// }

// // Bitwise on u8. Prints: 48 (0x30), 255, 240, 15
// test_bitwise :: proc() {
//     fmt.println("=== bitwise (u8) ===")
//     instrs: [dynamic]Instr

//     a := o_tmp("a", .U8)                               // 0xF0 & 0x3C = 0x30
//     append(&instrs, i_and(a, o_u8(0xF0), o_u8(0x3C)))
//     b := o_tmp("b", .U8)                               // 0xF0 | 0x0F = 0xFF
//     append(&instrs, i_or(b, o_u8(0xF0), o_u8(0x0F)))
//     c := o_tmp("c", .U8)                               // 0xFF ^ 0x0F = 0xF0
//     append(&instrs, i_xor(c, o_u8(0xFF), o_u8(0x0F)))
//     d := o_tmp("d", .U8)                               // ~0xF0 = 0x0F
//     append(&instrs, i_not(d, o_u8(0xF0)))

//     append(&instrs, i_print(a))
//     append(&instrs, i_print(b))
//     append(&instrs, i_print(c))
//     append(&instrs, i_print(d))
//     run(instrs)
// }

// // 1 << 4, 256 >> 4, and a signed shift.
// // Prints: 16, 16, -1  (i8 -128 >> 7 with arithmetic right-shift = -1)
// test_shifts :: proc() {
//     fmt.println("=== shifts ===")
//     instrs: [dynamic]Instr

//     a := o_tmp("a", .U32)                              // 16
//     append(&instrs, i_shl(a, o_u32(1), o_u32(4)))
//     b := o_tmp("b", .U32)                              // 16
//     append(&instrs, i_shr(b, o_u32(256), o_u32(4)))
//     c := o_tmp("c", .I8)                               // -1 (sign-extending shr)
//     append(&instrs, i_shr(c, o_i8(-128), o_i8(7)))

//     append(&instrs, i_print(a))
//     append(&instrs, i_print(b))
//     append(&instrs, i_print(c))
//     run(instrs)
// }

// // All six comparisons on i32.
// // Prints: true, false, true, true, false, true
// test_comparisons :: proc() {
//     fmt.println("=== comparisons (i32) ===")
//     instrs: [dynamic]Instr

//     eq := o_tmp("eq", .Bool)                           // 3 == 3
//     append(&instrs, i_cmp_eq(eq, o_i32(3), o_i32(3)))
//     ne := o_tmp("ne", .Bool)                           // 3 != 3
//     append(&instrs, i_cmp_ne(ne, o_i32(3), o_i32(3)))
//     lt := o_tmp("lt", .Bool)                           // 3 < 5
//     append(&instrs, i_cmp_lt(lt, o_i32(3), o_i32(5)))
//     le := o_tmp("le", .Bool)                           // 5 <= 5
//     append(&instrs, i_cmp_le(le, o_i32(5), o_i32(5)))
//     gt := o_tmp("gt", .Bool)                           // 5 > 5
//     append(&instrs, i_cmp_gt(gt, o_i32(5), o_i32(5)))
//     ge := o_tmp("ge", .Bool)                           // 5 >= 5
//     append(&instrs, i_cmp_ge(ge, o_i32(5), o_i32(5)))

//     append(&instrs, i_print(eq))
//     append(&instrs, i_print(ne))
//     append(&instrs, i_print(lt))
//     append(&instrs, i_print(le))
//     append(&instrs, i_print(gt))
//     append(&instrs, i_print(ge))
//     run(instrs)
// }

// // A tiny "program": is (3,4,5) a Pythagorean triple? 3*3 + 4*4 == 5*5.
// // Prints: true
// test_pythagoras :: proc() {
//     fmt.println("=== pythagoras (3,4,5) ===")
//     instrs: [dynamic]Instr

//     aa := o_tmp("aa", .I32)                            // 9
//     append(&instrs, i_mul(aa, o_i32(3), o_i32(3)))
//     bb := o_tmp("bb", .I32)                            // 16
//     append(&instrs, i_mul(bb, o_i32(4), o_i32(4)))
//     cc := o_tmp("cc", .I32)                            // 25
//     append(&instrs, i_mul(cc, o_i32(5), o_i32(5)))
//     sum := o_tmp("sum", .I32)                          // 25
//     append(&instrs, i_add(sum, aa, bb))
//     is_triple := o_tmp("is_triple", .Bool)             // true
//     append(&instrs, i_cmp_eq(is_triple, sum, cc))

//     append(&instrs, i_print(is_triple))
//     run(instrs)
// }

// // Wraparound and full-width behaviour.
// // Prints: 255 (u8: 200 + 55), 4294967295 (u32: ~0), 9223372036854775807 (i64 max)
// test_wide_types :: proc() {
//     fmt.println("=== wide types ===")
//     instrs: [dynamic]Instr

//     // u8 saturating-looking add that actually just fits: 200 + 55 = 255
//     a := o_tmp("a", .U8)
//     append(&instrs, i_add(a, o_u8(200), o_u8(55)))

//     // u32: ~0 = 0xFFFFFFFF = 4294967295
//     b := o_tmp("b", .U32)
//     append(&instrs, i_not(b, o_u32(0)))

//     // i64 max via shifts: (1 << 62) + ((1 << 62) - 1)
//     hi := o_tmp("hi", .I64)                            // 1 << 62
//     append(&instrs, i_shl(hi, o_i64(1), o_i64(62)))
//     hi_m1 := o_tmp("hi_m1", .I64)                      // (1<<62) - 1
//     append(&instrs, i_sub(hi_m1, hi, o_i64(1)))
//     imax := o_tmp("imax", .I64)                        // i64.max
//     append(&instrs, i_add(imax, hi, hi_m1))

//     append(&instrs, i_print(a))
//     append(&instrs, i_print(b))
//     append(&instrs, i_print(imax))
//     run(instrs)
// }
