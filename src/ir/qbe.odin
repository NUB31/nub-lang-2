package ir

import "core:fmt"
import "core:strings"

qbe_emit :: proc(sb: ^strings.Builder, program: ^Program) {
    for name, &func in program.funcs {
        qbe_emit_func(sb, name, &func)
        qbe_write_newline(sb)
    }
}

qbe_emit_func :: proc(sb: ^strings.Builder, name: string, func: ^Func) {
    if len(func.blocks) <= 0 {
        fmt.panicf("emit_func: func must have at least one block")
    }

    strings.write_string(sb, "export function $")
    strings.write_string(sb, name)
    strings.write_string(sb, "() {\n")
    strings.write_string(sb, "@start\n")
    strings.write_string(sb, "    jmp @b0\n")

    for block, i in func.blocks {
        qbe_write_label(sb, cast(BlockIndex)i)
        qbe_write_newline(sb)

        for instr in block.instructions {
            strings.write_string(sb, "    ")

            switch it in instr {
                case InstrAdd:
                    panic("add: not implemented")
                case InstrSub:
                    panic("sub: not implemented")
                case InstrMul:
                    panic("mul: not implemented")
                case InstrDiv:
                    panic("div: not implemented")
                case InstrMod:
                    panic("mod: not implemented")
                case InstrNeg:
                    panic("neg: not implemented")
                case InstrNot:
                    panic("not: not implemented")
                case InstrAnd:
                    panic("and: not implemented")
                case InstrOr:
                    panic("or: not implemented")
                case InstrXor:
                    panic("xor: not implemented")
                case InstrShl:
                    panic("shl: not implemented")
                case InstrShr:
                    panic("shr: not implemented")
                case InstrCmpEq:
                    panic("cmpeq: not implemented")
                case InstrCmpNe:
                    panic("cmpne: not implemented")
                case InstrCmpLt:
                    panic("cmplt: not implemented")
                case InstrCmpLe:
                    panic("cmple: not implemented")
                case InstrCmpGt:
                    panic("cmpgt: not implemented")
                case InstrCmpGe:
                    panic("cmpge: not implemented")
                case InstrCall:
                    panic("call: not implemented")
                case InstrCopy:
                    qbe_write_temp(sb, it.dest)
                    strings.write_string(sb, " =l copy ")
                    strings.write_u64(sb, it.value)
                case InstrPrint:
                    strings.write_string(sb, "call $_runtime_print(")
                    qbe_write_temp_with_type(sb, it.source)
                    strings.write_string(sb, ")")
            }

            qbe_write_newline(sb)
        }

        strings.write_string(sb, "    ")

        switch it in block.terminator {
            case TermInstrJmp:
                strings.write_string(sb, "jmp ")
                qbe_write_label(sb, it.dest)
            case TermInstrRet:
                strings.write_string(sb, "ret")
            case TermInstrJeq:
                strings.write_string(sb, "jnz ")
                qbe_write_temp(sb, it.source)
                qbe_write_seperator(sb)
                qbe_write_label(sb, it.dest_eq)
                qbe_write_seperator(sb)
                qbe_write_label(sb, it.dest_ne)
        }

        qbe_write_newline(sb)
    }

    strings.write_string(sb, "}\n")
}

qbe_write_temp :: proc(sb: ^strings.Builder, temp: Temp) {
    strings.write_string(sb, "%t")
    strings.write_int(sb, temp.num)
}

qbe_write_temp_with_type :: proc(sb: ^strings.Builder, temp: Temp) {
    switch temp.type {
    case .U8, .U16, .U32, .I8, .I16, .I32, .Bool:
            strings.write_string(sb, "w ")
        case .U64, .I64:
            strings.write_string(sb, "l ")
        case .F32:
            strings.write_string(sb, "s ")
        case .F64:
            strings.write_string(sb, "d ")
    }

    strings.write_string(sb, "%t")
    strings.write_int(sb, temp.num)
}

qbe_write_label :: proc(sb: ^strings.Builder, i: BlockIndex) {
    strings.write_string(sb, "@b")
    strings.write_int(sb, cast(int)i)
}

qbe_write_seperator :: proc(sb: ^strings.Builder) {
    strings.write_string(sb, ", ")
}

qbe_write_newline :: proc(sb: ^strings.Builder) {
    strings.write_string(sb, "\n")
}
