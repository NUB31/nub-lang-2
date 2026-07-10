package ir

import "core:fmt"

FuncEnv :: struct {
    temps: map[int]Constant,
}

resolve :: proc(env: ^FuncEnv, op: Operand) -> Constant {
    switch it in op {
        case Temp:     return env.temps[it.num]
        case Constant: return it
    }

    fmt.panicf("Failed to resolve %v", op)
}

eval_program :: proc(program: ^Program) {
    if "main" not_in program.funcs {
        fmt.panicf("Missing main func")
    }

    eval_func(program, &program.funcs["main"])
}

eval_func :: proc(program: ^Program, func: ^Func) {
    env: FuncEnv

    if "start" not_in func.blocks {
        fmt.panicf("Missing start block")
    }

    current_block := func.blocks["start"]

    loop: for true {
        for instr in current_block.instructions {
            switch it in instr {
                case InstrAdd:
                    eval_add(&env, it)
                case InstrSub:
                    eval_sub(&env, it)
                case InstrMul:
                    eval_mul(&env, it)
                case InstrDiv:
                    eval_div(&env, it)
                case InstrMod:
                    eval_mod(&env, it)
                case InstrNeg:
                    eval_neg(&env, it)
                case InstrNot:
                    eval_not(&env, it)
                case InstrAnd:
                    eval_and(&env, it)
                case InstrOr:
                    eval_or (&env, it)
                case InstrXor:
                    eval_xor(&env, it)
                case InstrShl:
                    eval_shl(&env, it)
                case InstrShr:
                    eval_shr(&env, it)
                case InstrCmpEq:
                    eval_cmp_eq(&env, it)
                case InstrCmpNe:
                    eval_cmp_ne(&env, it)
                case InstrCmpLt:
                    eval_cmp_lt(&env, it)
                case InstrCmpLe:
                    eval_cmp_le(&env, it)
                case InstrCmpGt:
                    eval_cmp_gt(&env, it)
                case InstrCmpGe:
                    eval_cmp_ge(&env, it)
                case InstrCall:
                    eval_func(program, &program.funcs[it.func])
                case InstrPrint:
                    fmt.println(resolve(&env, it.source))
                case:
                    fmt.panicf("illegal instruction %v", instr)
            }
        }

        switch it in current_block.terminator {
            case TermInstrJmp: {
                current_block = func.blocks[it.dest]
            }
            case TermInstrJeq: {
                source := resolve(&env, it.source)
                if val, ok := source.(bool); ok {
                    if val {
                        current_block = func.blocks[it.dest_eq]
                    } else {
                        current_block = func.blocks[it.dest_ne]
                    }
                } else {
                    fmt.panicf("Source in jeq instruction must be a boolean")
                }
            }
            case TermInstrRet: {
                break loop
            }
            case: {
                panic("illegal terminator")
            }
        }
    }
}

eval_add :: proc(env: ^FuncEnv, instr: InstrAdd) {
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

    env.temps[instr.dest.num] = result
}

eval_sub :: proc(env: ^FuncEnv, instr: InstrSub) {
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

    env.temps[instr.dest.num] = result
}

eval_mul :: proc(env: ^FuncEnv, instr: InstrMul) {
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

    env.temps[instr.dest.num] = result
}

eval_div :: proc(env: ^FuncEnv, instr: InstrDiv) {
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

    env.temps[instr.dest.num] = result
}

eval_mod :: proc(env: ^FuncEnv, instr: InstrMod) {
    left  := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch instr.dest.type {
        case .U8:   result = left.(u8)  % right.(u8)
        case .U16:  result = left.(u16) % right.(u16)
        case .U32:  result = left.(u32) % right.(u32)
        case .U64:  result = left.(u64) % right.(u64)
        case .I8:   result = left.(i8)  % right.(i8)
        case .I16:  result = left.(i16) % right.(i16)
        case .I32:  result = left.(i32) % right.(i32)
        case .I64:  result = left.(i64) % right.(i64)
        case .F32, .F64, .Bool: panic("Result of a mod instruction cannot be a f32, f64 or bool")
    }

    env.temps[instr.dest.num] = result
}

eval_neg :: proc(env: ^FuncEnv, instr: InstrNeg) {
    src := resolve(env, instr.source)

    result: Constant

    switch instr.dest.type {
        case .U8:   result = -src.(u8)
        case .U16:  result = -src.(u16)
        case .U32:  result = -src.(u32)
        case .U64:  result = -src.(u64)
        case .I8:   result = -src.(i8)
        case .I16:  result = -src.(i16)
        case .I32:  result = -src.(i32)
        case .I64:  result = -src.(i64)
        case .F32:  result = -src.(f32)
        case .F64:  result = -src.(f64)
        case .Bool: panic("Result of a neg instruction cannot be a bool")
    }

    env.temps[instr.dest.num] = result
}

eval_not :: proc(env: ^FuncEnv, instr: InstrNot) {
    src := resolve(env, instr.source)

    result: Constant

    switch instr.dest.type {
        case .U8:   result = ~src.(u8)
        case .U16:  result = ~src.(u16)
        case .U32:  result = ~src.(u32)
        case .U64:  result = ~src.(u64)
        case .I8:   result = ~src.(i8)
        case .I16:  result = ~src.(i16)
        case .I32:  result = ~src.(i32)
        case .I64:  result = ~src.(i64)
        case .F32, .F64, .Bool: panic("Result of a not instruction cannot be a f32, f64 or bool")
    }

    env.temps[instr.dest.num] = result
}

eval_and :: proc(env: ^FuncEnv, instr: InstrAnd) {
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

    env.temps[instr.dest.num] = result
}

eval_or :: proc(env: ^FuncEnv, instr: InstrOr) {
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

    env.temps[instr.dest.num] = result
}

eval_xor :: proc(env: ^FuncEnv, instr: InstrXor) {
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
        case .F32, .F64, .Bool: panic("Result of a xor instruction cannot be a f32, f64 or bool")
    }

    env.temps[instr.dest.num] = result
}

eval_shl :: proc(env: ^FuncEnv, instr: InstrShl) {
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
        case .F32, .F64, .Bool: panic("Result of a shl instruction cannot be a f32, f64 or bool")
    }

    env.temps[instr.dest.num] = result
}

eval_shr :: proc(env: ^FuncEnv, instr: InstrShr) {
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
        case .F32, .F64, .Bool: panic("Result of a shr instruction cannot be a f32, f64 or bool")
    }

    env.temps[instr.dest.num] = result
}

eval_cmp_eq :: proc(env: ^FuncEnv, instr: InstrCmpEq) {
    assert(instr.dest.type == .Bool, "Destination of a cmp_eq instruction must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = it == right.(u8)
        case u16:  result = it == right.(u16)
        case u32:  result = it == right.(u32)
        case u64:  result = it == right.(u64)
        case i8:   result = it == right.(i8)
        case i16:  result = it == right.(i16)
        case i32:  result = it == right.(i32)
        case i64:  result = it == right.(i64)
        case f32:  result = it == right.(f32)
        case f64:  result = it == right.(f64)
        case bool: result = it == right.(bool)
    }

    env.temps[instr.dest.num] = result
}

eval_cmp_ne :: proc(env: ^FuncEnv, instr: InstrCmpNe) {
    assert(instr.dest.type == .Bool, "Destination of a cmp_ne instruction must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = it != right.(u8)
        case u16:  result = it != right.(u16)
        case u32:  result = it != right.(u32)
        case u64:  result = it != right.(u64)
        case i8:   result = it != right.(i8)
        case i16:  result = it != right.(i16)
        case i32:  result = it != right.(i32)
        case i64:  result = it != right.(i64)
        case f32:  result = it != right.(f32)
        case f64:  result = it != right.(f64)
        case bool: result = it != right.(bool)
    }

    env.temps[instr.dest.num] = result
}

eval_cmp_lt :: proc(env: ^FuncEnv, instr: InstrCmpLt) {
    assert(instr.dest.type == .Bool, "Destination of a cmp_lt instruction must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = it < right.(u8)
        case u16:  result = it < right.(u16)
        case u32:  result = it < right.(u32)
        case u64:  result = it < right.(u64)
        case i8:   result = it < right.(i8)
        case i16:  result = it < right.(i16)
        case i32:  result = it < right.(i32)
        case i64:  result = it < right.(i64)
        case f32:  result = it < right.(f32)
        case f64:  result = it < right.(f64)
        case bool: panic("Operands of a cmp_lt instruction cannot be a bool")
    }

    env.temps[instr.dest.num] = result
}

eval_cmp_le :: proc(env: ^FuncEnv, instr: InstrCmpLe) {
    assert(instr.dest.type == .Bool, "Destination of a cmp_le instruction must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = it <= right.(u8)
        case u16:  result = it <= right.(u16)
        case u32:  result = it <= right.(u32)
        case u64:  result = it <= right.(u64)
        case i8:   result = it <= right.(i8)
        case i16:  result = it <= right.(i16)
        case i32:  result = it <= right.(i32)
        case i64:  result = it <= right.(i64)
        case f32:  result = it <= right.(f32)
        case f64:  result = it <= right.(f64)
        case bool: panic("Operands of a cmp_le instruction cannot be a bool")
    }

    env.temps[instr.dest.num] = result
}

eval_cmp_gt :: proc(env: ^FuncEnv, instr: InstrCmpGt) {
    assert(instr.dest.type == .Bool, "Destination of a cmp_gt instruction must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = it > right.(u8)
        case u16:  result = it > right.(u16)
        case u32:  result = it > right.(u32)
        case u64:  result = it > right.(u64)
        case i8:   result = it > right.(i8)
        case i16:  result = it > right.(i16)
        case i32:  result = it > right.(i32)
        case i64:  result = it > right.(i64)
        case f32:  result = it > right.(f32)
        case f64:  result = it > right.(f64)
        case bool: panic("Operands of a cmp_gt instruction cannot be a bool")
    }

    env.temps[instr.dest.num] = result
}

eval_cmp_ge :: proc(env: ^FuncEnv, instr: InstrCmpGe) {
    assert(instr.dest.type == .Bool, "Destination of a cmp_ge instruction must be a bool")

    left := resolve(env, instr.left)
    right := resolve(env, instr.right)

    result: Constant

    switch it in (left) {
        case u8:   result = it >= right.(u8)
        case u16:  result = it >= right.(u16)
        case u32:  result = it >= right.(u32)
        case u64:  result = it >= right.(u64)
        case i8:   result = it >= right.(i8)
        case i16:  result = it >= right.(i16)
        case i32:  result = it >= right.(i32)
        case i64:  result = it >= right.(i64)
        case f32:  result = it >= right.(f32)
        case f64:  result = it >= right.(f64)
        case bool: panic("Operands of a cmp_ge instruction cannot be a bool")
    }

    env.temps[instr.dest.num] = result
}

eval_print :: proc(env: ^FuncEnv, instr: InstrPrint) {
    fmt.println(resolve(env, instr.source))
}
