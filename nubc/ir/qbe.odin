package ir

import "core:fmt"
import "core:strings"

@(private)
format_operand :: proc(fi: ^fmt.Info, arg: any, verb: rune) -> bool {
    switch it in arg.(Operand) {
        case OperandTemp:  return format_operand_temp(fi, it, verb)
        case OperandConst: return format_operand_const(fi, it, verb)
        case OperandFunc:  return format_operand_func(fi, it, verb)
    }

    return false
}

@(private)
format_operand_temp :: proc(fi: ^fmt.Info, arg: any, verb: rune) -> bool {
    temp := arg.(OperandTemp)
    fmt.fmt_string(fi, "%t", verb)
    fmt.fmt_int(fi, u64(temp.num), false, 32, verb)
    return true
}

@(private)
format_operand_const :: proc(fi: ^fmt.Info, arg: any, verb: rune) -> bool {
    const := arg.(OperandConst)

    switch it in const {
        case u8:   fmt.fmt_int(fi, u64(it), false, 8, verb)
        case u16:  fmt.fmt_int(fi, u64(it), false, 16, verb)
        case u32:  fmt.fmt_int(fi, u64(it), false, 32, verb)
        case u64:  fmt.fmt_int(fi, u64(it), false, 64, verb)
        case i8:   fmt.fmt_int(fi, u64(it), true, 8, verb)
        case i16:  fmt.fmt_int(fi, u64(it), true, 16, verb)
        case i32:  fmt.fmt_int(fi, u64(it), true, 32, verb)
        case i64:  fmt.fmt_int(fi, u64(it), true, 64, verb)
        case bool: fmt.fmt_int(fi, u64(it), false, 8, verb)
        case f32:  fmt.fmt_string(fi, "s_", verb); fmt.fmt_float(fi, f64(it), 32, verb)
        case f64:  fmt.fmt_string(fi, "d_", verb); fmt.fmt_float(fi, f64(it), 64, verb)
    }

    return true
}

@(private)
format_operand_func :: proc(fi: ^fmt.Info, arg: any, verb: rune) -> bool {
    func := arg.(OperandFunc)
    fmt.fmt_string(fi, "$", verb)
    fmt.fmt_string(fi, func.name, verb)
    return true
}

qbe_emit :: proc(sb: ^strings.Builder, program: ^Program) {
    err: fmt.Register_User_Formatter_Error
    err = fmt.register_user_formatter(typeid_of(Operand), format_operand)
    assert(err == .None || err == .Formatter_Previously_Found)
    err = fmt.register_user_formatter(typeid_of(OperandConst), format_operand_const)
    assert(err == .None || err == .Formatter_Previously_Found)
    err = fmt.register_user_formatter(typeid_of(OperandFunc), format_operand_func)
    assert(err == .None || err == .Formatter_Previously_Found)
    err = fmt.register_user_formatter(typeid_of(OperandTemp), format_operand_temp)
    assert(err == .None || err == .Formatter_Previously_Found)

    for name, &func in program.funcs {
        qbe_emit_func(sb, name, &func)
    }
}

qbe_emit_func :: proc(sb: ^strings.Builder, name: string, func: ^Func) {
    assert(len(func.blocks) > 0, "emit_func: func must have at least one block")

    fmt.sbprintfln(sb, "export function $%v() {{", name)
    fmt.sbprintfln(sb, "@start")
    fmt.sbprintfln(sb, "    jmp @b0")

    for block, i in func.blocks {
        fmt.sbprintfln(sb, "@b%v", i)

        for instr in block.instructions {
            fmt.sbprint(sb, "    ")

            switch it in instr {
                case InstrAdd: qbe_write_instruction(sb, it.dest, "add", it.left, it.right)
                case InstrSub: qbe_write_instruction(sb, it.dest, "sub", it.left, it.right)
                case InstrMul: qbe_write_instruction(sb, it.dest, "mul", it.left, it.right)
                case InstrDiv: {
                    #partial switch get_operand_type(it.dest) {
                        case .U8, .U16, .U32, .U64: qbe_write_instruction(sb, it.dest, "udiv", it.left, it.right)
                        case .I8, .I16, .I32, .I64: qbe_write_instruction(sb, it.dest, "div", it.left, it.right)
                        case: panic("invalid operand type for div instruction")
                    }
                }
                case InstrMod: {
                    #partial switch get_operand_type(it.dest) {
                        case .U8, .U16, .U32, .U64: qbe_write_instruction(sb, it.dest, "urem", it.left, it.right)
                        case .I8, .I16, .I32, .I64: qbe_write_instruction(sb, it.dest, "rem", it.left, it.right)
                        case: panic("invalid operand type for mod instruction")
                    }
                }
                case InstrNeg:   panic("neg: not implemented")
                case InstrNot:   panic("not: not implemented")
                case InstrAnd:   panic("and: not implemented")
                case InstrOr:    panic("or: not implemented")
                case InstrXor:   panic("xor: not implemented")
                case InstrShl:   panic("shl: not implemented")
                case InstrShr:   panic("shr: not implemented")
                case InstrCmpEq: panic("cmpeq: not implemented")
                case InstrCmpNe: panic("cmpne: not implemented")
                case InstrCmpLt: panic("cmplt: not implemented")
                case InstrCmpLe: panic("cmple: not implemented")
                case InstrCmpGt: panic("cmpgt: not implemented")
                case InstrCmpGe: panic("cmpge: not implemented")
                case InstrCall:  qbe_write_call(sb, nil, it)
            }

            fmt.sbprintln(sb)
        }

        fmt.sbprint(sb, "    ")

        switch it in block.terminator {
            case TermInstrJmp: fmt.sbprintf(sb, "jmp @b%v", it.dest)
            case TermInstrRet: fmt.sbprintf(sb, "ret")
            case TermInstrJeq: fmt.sbprintf(sb, "jnz %v, @b%v, @b%v", it.source, it.dest_eq, it.dest_ne)
        }

        fmt.sbprintln(sb)
    }

    fmt.sbprintfln(sb, "}}")
}

qbe_write_instruction :: proc(sb: ^strings.Builder, dest: Maybe(OperandTemp), instruction: string, args: ..Operand) {
    if dest_val, ok := dest.(OperandTemp); ok {
        fmt.sbprintf(sb, "%v =%v ", dest_val, qbe_map_type(get_operand_type(dest_val)))
    }

    fmt.sbprint(sb, instruction)

    if (len(args) > 0) {
        fmt.sbprintf(sb, " %v", args[0])

        for arg in args[1:] {
            fmt.sbprintf(sb, ", %v", arg)
        }
    }
}

qbe_write_call :: proc(sb: ^strings.Builder, dest: Maybe(OperandTemp), call: InstrCall) {
    if dest_val, ok := dest.(OperandTemp); ok {
        fmt.sbprintf(sb, "%v =%v ", dest_val, qbe_map_type(dest_val.type, .ABI))
    }

    fmt.sbprintf(sb, "call %v(", call.func)

    for parameter in call.parameters {
        fmt.sbprintf(sb, "%v %v, ", qbe_map_type(get_operand_type(parameter), .ABI), parameter)
    }

    fmt.sbprint(sb, ")")
}

qbe_map_type :: proc(type: Type, kind: enum { BASE, ABI } = .BASE) -> string {
    switch kind {
        case .BASE: {
            switch type {
                case .U8, .U16, .U32, .I8, .I16, .I32, .Bool: return "w"
                case .U64, .I64:                              return "l"
                case .F32:                                    return "s"
                case .F64:                                    return "d"
            }
        }
        case .ABI: {
            switch type {
                case .U8, .Bool: return "ub"
                case .U16:       return "uh"
                case .I8:        return "sb"
                case .I16:       return "sh"
                case .U32, .I32: return "w"
                case .U64, .I64: return "l"
                case .F32:       return "s"
                case .F64:       return "d"
            }
        }
    }

    fmt.panicf("qbe_map_type: invalid type %v", type)
}
