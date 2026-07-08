package main

import "core:fmt"

Type :: enum {
    U8, U16, U32, U64,
    I8, I16, I32, I64,
    F32, F64,
    Bool,
}

Temp :: struct {
    name: string,
    type: Type,
}

Constant :: union {
    u8, u16, u32, u64,
    i8, i16, i32, i64,
    f32, f64,
    bool,
}

Operand :: union {
    Temp,
    Constant,
}

Instr :: union {
    InstrAdd,
    InstrSub,
    InstrMul,
    InstrDiv,

    InstrAnd,
    InstrOr,
    InstrXor,
    InstrShl,
    InstrShr,

    InstrCmpEq,
    InstrCmpNe,
    InstrCmpLt,
    InstrCmpLe,
    InstrCmpGt,
    InstrCmpGe,

    InstrPrint,
}

InstrAdd :: struct { dest: Temp, left: Operand, right: Operand }
InstrSub :: struct { dest: Temp, left: Operand, right: Operand }
InstrMul :: struct { dest: Temp, left: Operand, right: Operand }
InstrDiv :: struct { dest: Temp, left: Operand, right: Operand }

InstrAnd :: struct { dest: Temp, left, right: Operand }
InstrOr  :: struct { dest: Temp, left, right: Operand }
InstrXor :: struct { dest: Temp, left, right: Operand }
InstrShl :: struct { dest: Temp, left, right: Operand }
InstrShr :: struct { dest: Temp, left, right: Operand }

InstrCmpEq :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpNe :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpLt :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpLe :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpGt :: struct { dest: Temp, left: Operand, right: Operand }
InstrCmpGe :: struct { dest: Temp, left: Operand, right: Operand }

InstrPrint :: struct { source: Operand }

o_tmp :: proc(name: string, type: Type) -> Temp {
    return { name = name, type = type}
}

o_u8 :: proc(num: u8) -> Constant {
    return num
}

o_u16 :: proc(num: u16) -> Constant {
    return num
}

o_u32 :: proc(num: u32) -> Constant {
    return num
}

o_u64 :: proc(num: u64) -> Constant {
    return num
}

o_i8 :: proc(num: i8) -> Constant {
    return num
}

o_i16 :: proc(num: i16) -> Constant {
    return num
}

o_i32 :: proc(num: i32) -> Constant {
    return num
}

o_i64 :: proc(num: i64) -> Constant {
    return num
}

o_f32 :: proc(num: f32) -> Constant {
    return num
}

o_f64 :: proc(num: f64) -> Constant {
    return num
}

o_bool :: proc(value: bool) -> Constant {
    return value
}

i_add :: proc(dest: Temp, left: Operand, right: Operand) -> InstrAdd {
    return { dest = dest, left = left, right = right }
}

i_sub :: proc(dest: Temp, left: Operand, right: Operand) -> InstrSub {
    return { dest = dest, left = left, right = right }
}

i_mul :: proc(dest: Temp, left: Operand, right: Operand) -> InstrMul {
    return { dest = dest, left = left, right = right }
}

i_div :: proc(dest: Temp, left: Operand, right: Operand) -> InstrDiv {
    return { dest = dest, left = left, right = right }
}

i_and :: proc(dest: Temp, left, right: Operand) -> InstrAnd {
	return { dest = dest, left = left, right = right }
}

i_or :: proc(dest: Temp, left, right: Operand) -> InstrOr  {
	return { dest = dest, left = left, right = right }
}

i_xor :: proc(dest: Temp, left, right: Operand) -> InstrXor {
	return { dest = dest, left = left, right = right }
}

i_shl :: proc(dest: Temp, left, right: Operand) -> InstrShl {
	return { dest = dest, left = left, right = right }
}

i_shr :: proc(dest: Temp, left, right: Operand) -> InstrShr {
	return { dest = dest, left = left, right = right }
}

i_cmp_eq :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpEq {
    return { dest = dest, left = left, right = right }
}

i_cmp_ne :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpNe {
    return { dest = dest, left = left, right = right }
}

i_cmp_lt :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpLt {
    return { dest = dest, left = left, right = right }
}

i_cmp_le :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpLe {
    return { dest = dest, left = left, right = right }
}

i_cmp_gt :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpGt {
    return { dest = dest, left = left, right = right }
}

i_cmp_ge :: proc(dest: Temp, left: Operand, right: Operand) -> InstrCmpGe {
    return { dest = dest, left = left, right = right }
}

i_print :: proc(source: Operand) -> InstrPrint {
    return { source = source }
}

Env :: map[string]Constant

main :: proc() {
    instrs: [dynamic]Instr

    t1 := o_tmp("t1", .U64)
    append(&instrs, i_add(t1, o_u64(34), o_u64(35)))
    t2 := o_tmp("t2", .U64)
    append(&instrs, i_add(t2, t1, o_u64(10)))
    t3 := o_tmp("t3", .U64)
    append(&instrs, i_sub(t3, t2, o_u64(10)))
    append(&instrs, i_print(t3))

    env: Env

    for instr in instrs {
        eval(&env, instr)
    }
}

resolve :: proc(env: ^Env, op: Operand) -> Constant {
    switch it in op {
        case Temp:     return env[it.name]
        case Constant: return it
    }

    fmt.panicf("Failed to resolve %v", op)
}

eval :: proc(env: ^Env, instr: Instr) {
    switch it in instr {
        case InstrAdd: eval_add(env, it)
        case InstrSub: eval_sub(env, it)
        case InstrMul: eval_mul(env, it)
        case InstrDiv: eval_div(env, it)

        case InstrAnd:   eval_and(env, it)
        case InstrOr:    eval_or (env, it)
        case InstrXor:   eval_xor(env, it)
        case InstrShl:   eval_shl(env, it)
        case InstrShr:   eval_shr(env, it)

        case InstrCmpEq: eval_cmp_eq(env, it)
        case InstrCmpNe: eval_cmp_ne(env, it)
        case InstrCmpLt: eval_cmp_lt(env, it)
        case InstrCmpLe: eval_cmp_le(env, it)
        case InstrCmpGt: eval_cmp_gt(env, it)
        case InstrCmpGe: eval_cmp_ge(env, it)

        case InstrPrint: eval_print(env, it)
    }
}

eval_add :: proc(env: ^Env, instr: InstrAdd) {
    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch (instr.dest.type) {
        case .U8:	result = left.(u8) + right.(u8)
        case .U16:	result = left.(u16) + right.(u16)
        case .U32:	result = left.(u32) + right.(u32)
        case .U64:	result = left.(u64) + right.(u64)
        case .I8:	result = left.(i8) + right.(i8)
        case .I16:	result = left.(i16) + right.(i16)
        case .I32:	result = left.(i32) + right.(i32)
        case .I64:	result = left.(i64) + right.(i64)
        case .F32:	result = left.(f32) + right.(f32)
        case .F64:	result = left.(f64) + right.(f64)
        case .Bool: panic("Result of an add instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_sub :: proc(env: ^Env, instr: InstrSub) {
    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch (instr.dest.type) {
        case .U8:	result = left.(u8) - right.(u8)
        case .U16:	result = left.(u16) - right.(u16)
        case .U32:	result = left.(u32) - right.(u32)
        case .U64:	result = left.(u64) - right.(u64)
        case .I8:	result = left.(i8) - right.(i8)
        case .I16:	result = left.(i16) - right.(i16)
        case .I32:	result = left.(i32) - right.(i32)
        case .I64:	result = left.(i64) - right.(i64)
        case .F32:	result = left.(f32) - right.(f32)
        case .F64:	result = left.(f64) - right.(f64)
        case .Bool: panic("Result of a sub instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_mul :: proc(env: ^Env, instr: InstrMul) {
    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch (instr.dest.type) {
        case .U8:	result = left.(u8) * right.(u8)
        case .U16:	result = left.(u16) * right.(u16)
        case .U32:	result = left.(u32) * right.(u32)
        case .U64:	result = left.(u64) * right.(u64)
        case .I8:	result = left.(i8) * right.(i8)
        case .I16:	result = left.(i16) * right.(i16)
        case .I32:	result = left.(i32) * right.(i32)
        case .I64:	result = left.(i64) * right.(i64)
        case .F32:	result = left.(f32) * right.(f32)
        case .F64:	result = left.(f64) * right.(f64)
        case .Bool: panic("Result of a mul instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_div :: proc(env: ^Env, instr: InstrDiv) {
    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch (instr.dest.type) {
        case .U8:	result = left.(u8) / right.(u8)
        case .U16:	result = left.(u16) / right.(u16)
        case .U32:	result = left.(u32) / right.(u32)
        case .U64:	result = left.(u64) / right.(u64)
        case .I8:	result = left.(i8) / right.(i8)
        case .I16:	result = left.(i16) / right.(i16)
        case .I32:	result = left.(i32) / right.(i32)
        case .I64:	result = left.(i64) / right.(i64)
        case .F32:	result = left.(f32) / right.(f32)
        case .F64:	result = left.(f64) / right.(f64)
        case .Bool: panic("Result of a div instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_and :: proc(env: ^Env, instr: InstrAnd) {
    left  := resolve(env, instr.left)
    right := resolve(env, instr.right)
    result: Constant
    switch instr.dest.type {
        case .U8:   result = left.(u8)  & right.(u8)
        case .U16:  result = left.(u16) & right.(u16)
        case .U32:  result = left.(u32) & right.(u32)
        case .U64:  result = left.(u64) & right.(u64)
        case .I8:   result = left.(i8)  & right.(i8)
        case .I16:  result = left.(i16) & right.(i16)
        case .I32:  result = left.(i32) & right.(i32)
        case .I64:  result = left.(i64) & right.(i64)
        case .F32, .F64, .Bool: panic("Result of an and instruction cannot be a f32, f64 or bool")
    }
    env[instr.dest.name] = result
}

eval_or :: proc(env: ^Env, instr: InstrOr) {
    left  := resolve(env, instr.left)
    right := resolve(env, instr.right)
    result: Constant
    switch instr.dest.type {
        case .U8:   result = left.(u8)  | right.(u8)
        case .U16:  result = left.(u16) | right.(u16)
        case .U32:  result = left.(u32) | right.(u32)
        case .U64:  result = left.(u64) | right.(u64)
        case .I8:   result = left.(i8)  | right.(i8)
        case .I16:  result = left.(i16) | right.(i16)
        case .I32:  result = left.(i32) | right.(i32)
        case .I64:  result = left.(i64) | right.(i64)
        case .F32, .F64, .Bool: panic("Result of an or instruction cannot be a f32, f64 or bool")
    }
    env[instr.dest.name] = result
}

eval_xor :: proc(env: ^Env, instr: InstrXor) {
    left  := resolve(env, instr.left)
    right := resolve(env, instr.right)
    result: Constant
    switch instr.dest.type {
        case .U8:   result = left.(u8)  ~ right.(u8)
        case .U16:  result = left.(u16) ~ right.(u16)
        case .U32:  result = left.(u32) ~ right.(u32)
        case .U64:  result = left.(u64) ~ right.(u64)
        case .I8:   result = left.(i8)  ~ right.(i8)
        case .I16:  result = left.(i16) ~ right.(i16)
        case .I32:  result = left.(i32) ~ right.(i32)
        case .I64:  result = left.(i64) ~ right.(i64)
        case .F32, .F64, .Bool: panic("Result of an xor instruction cannot be a f32, f64 or bool")
    }
    env[instr.dest.name] = result
}

eval_shl :: proc(env: ^Env, instr: InstrShl) {
    left  := resolve(env, instr.left)
    right := resolve(env, instr.right)
    result: Constant
    switch instr.dest.type {
        case .U8:   result = left.(u8)  << right.(u8)
        case .U16:  result = left.(u16) << right.(u16)
        case .U32:  result = left.(u32) << right.(u32)
        case .U64:  result = left.(u64) << right.(u64)
        case .I8:   result = left.(i8)  << u8(right.(i8))
        case .I16:  result = left.(i16) << u16(right.(i16))
        case .I32:  result = left.(i32) << u32(right.(i32))
        case .I64:  result = left.(i64) << u64(right.(i64))
        case .F32, .F64, .Bool: panic("Result of an shl instruction cannot be a f32, f64 or bool")
    }
    env[instr.dest.name] = result
}

eval_shr :: proc(env: ^Env, instr: InstrShr) {
    left  := resolve(env, instr.left)
    right := resolve(env, instr.right)
    result: Constant
    switch instr.dest.type {
        case .U8:   result = left.(u8)  >> right.(u8)
        case .U16:  result = left.(u16) >> right.(u16)
        case .U32:  result = left.(u32) >> right.(u32)
        case .U64:  result = left.(u64) >> right.(u64)
        case .I8:   result = left.(i8)  >> u8(right.(i8))
        case .I16:  result = left.(i16) >> u16(right.(i16))
        case .I32:  result = left.(i32) >> u32(right.(i32))
        case .I64:  result = left.(i64) >> u64(right.(i64))
        case .F32, .F64, .Bool: panic("Result of an shr instruction cannot be a f32, f64 or bool")
    }
    env[instr.dest.name] = result
}

eval_cmp_eq :: proc(env: ^Env, instr: InstrCmpEq) {
    assert(instr.dest.type == .Bool, "Destination if cmp_eq must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = left.(u8) == right.(u8)
        case u16:  result = left.(u16) == right.(u16)
        case u32:  result = left.(u32) == right.(u32)
        case u64:  result = left.(u64) == right.(u64)
        case i8:   result = left.(i8) == right.(i8)
        case i16:  result = left.(i16) == right.(i16)
        case i32:  result = left.(i32) == right.(i32)
        case i64:  result = left.(i64) == right.(i64)
        case f32:  result = left.(f32) == right.(f32)
        case f64:  result = left.(f64) == right.(f64)
        case bool: result = left.(bool) == right.(bool)
    }

    env[instr.dest.name] = result
}

eval_cmp_ne :: proc(env: ^Env, instr: InstrCmpNe) {
    assert(instr.dest.type == .Bool, "Destination if cmp_ne must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = left.(u8) != right.(u8)
        case u16:  result = left.(u16) != right.(u16)
        case u32:  result = left.(u32) != right.(u32)
        case u64:  result = left.(u64) != right.(u64)
        case i8:   result = left.(i8) != right.(i8)
        case i16:  result = left.(i16) != right.(i16)
        case i32:  result = left.(i32) != right.(i32)
        case i64:  result = left.(i64) != right.(i64)
        case f32:  result = left.(f32) != right.(f32)
        case f64:  result = left.(f64) != right.(f64)
        case bool: result = left.(bool) != right.(bool)
    }

    env[instr.dest.name] = result
}

eval_cmp_lt :: proc(env: ^Env, instr: InstrCmpLt) {
    assert(instr.dest.type == .Bool, "Destination if cmp_lt must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = left.(u8) < right.(u8)
        case u16:  result = left.(u16) < right.(u16)
        case u32:  result = left.(u32) < right.(u32)
        case u64:  result = left.(u64) < right.(u64)
        case i8:   result = left.(i8) < right.(i8)
        case i16:  result = left.(i16) < right.(i16)
        case i32:  result = left.(i32) < right.(i32)
        case i64:  result = left.(i64) < right.(i64)
        case f32:  result = left.(f32) < right.(f32)
        case f64:  result = left.(f64) < right.(f64)
        case bool: panic("Operands of a cmp_lt instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_cmp_le :: proc(env: ^Env, instr: InstrCmpLe) {
    assert(instr.dest.type == .Bool, "Destination if cmp_le must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = left.(u8) <= right.(u8)
        case u16:  result = left.(u16) <= right.(u16)
        case u32:  result = left.(u32) <= right.(u32)
        case u64:  result = left.(u64) <= right.(u64)
        case i8:   result = left.(i8) <= right.(i8)
        case i16:  result = left.(i16) <= right.(i16)
        case i32:  result = left.(i32) <= right.(i32)
        case i64:  result = left.(i64) <= right.(i64)
        case f32:  result = left.(f32) <= right.(f32)
        case f64:  result = left.(f64) <= right.(f64)
        case bool: panic("Operands of a cmp_le instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_cmp_gt :: proc(env: ^Env, instr: InstrCmpGt) {
    assert(instr.dest.type == .Bool, "Destination if cmp_gt must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = left.(u8) > right.(u8)
        case u16:  result = left.(u16) > right.(u16)
        case u32:  result = left.(u32) > right.(u32)
        case u64:  result = left.(u64) > right.(u64)
        case i8:   result = left.(i8) > right.(i8)
        case i16:  result = left.(i16) > right.(i16)
        case i32:  result = left.(i32) > right.(i32)
        case i64:  result = left.(i64) > right.(i64)
        case f32:  result = left.(f32) > right.(f32)
        case f64:  result = left.(f64) > right.(f64)
        case bool: panic("Operands of a cmp_gt instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_cmp_ge :: proc(env: ^Env, instr: InstrCmpGe) {
    assert(instr.dest.type == .Bool, "Destination if cmp_ge must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = left.(u8) >= right.(u8)
        case u16:  result = left.(u16) >= right.(u16)
        case u32:  result = left.(u32) >= right.(u32)
        case u64:  result = left.(u64) >= right.(u64)
        case i8:   result = left.(i8) >= right.(i8)
        case i16:  result = left.(i16) >= right.(i16)
        case i32:  result = left.(i32) >= right.(i32)
        case i64:  result = left.(i64) >= right.(i64)
        case f32:  result = left.(f32) >= right.(f32)
        case f64:  result = left.(f64) >= right.(f64)
        case bool: panic("Operands of a cmp_ge instruction cannot be a bool")
    }

    env[instr.dest.name] = result
}

eval_print :: proc(env: ^Env, instr: InstrPrint) {
    fmt.println(resolve(env, instr.source))
}
