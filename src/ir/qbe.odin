package ir

import "core:os"
import "core:fmt"
import "core:strings"

QbeEnv :: struct {
    sb: strings.Builder
}

emit_qbe :: proc(program: ^Program) {
    env: QbeEnv

    for name, &func in program.funcs {
        emit_func(&env, name, &func)
        strings.write_string(&env.sb, "\n")
    }

    fmt.println(transmute(string) env.sb.buf[:])

    err := os.write_entire_file("out.ssa", transmute(string) env.sb.buf[:])
    if err != nil {
        fmt.panicf("%v", err)
    }

    if !run_command({"qbe", "out.ssa", "-o", "out.S"}) {
        assert(false)
    }

    if !run_command({"gcc", "out.S", "-o", "out"}) {
        assert(false)
    }
}

emit_func :: proc(env: ^QbeEnv, name: string, func: ^Func) {
    if len(func.blocks) <= 0 {
        fmt.panicf("emit_func: func must have at least one block")
    }

    strings.write_string(&env.sb, "export function $")
    strings.write_string(&env.sb, name)
    strings.write_string(&env.sb, "() {\n")
    strings.write_string(&env.sb, "@start\n")
    strings.write_string(&env.sb, "    jmp @b0\n")

    for block, i in func.blocks {
        strings.write_string(&env.sb, "@b")
        strings.write_int(&env.sb, i)
        strings.write_string(&env.sb, "\n")

        for instr in block.instructions {
            strings.write_string(&env.sb, "    ")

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
                case InstrPrint:
                    panic("print: not implemented")
            }

            strings.write_string(&env.sb, "\n")
        }

        strings.write_string(&env.sb, "    ")

        switch it in block.terminator {
            case TermInstrJmp:
                strings.write_string(&env.sb, "jmp @")
                strings.write_int(&env.sb, cast(int)it.dest)
            case TermInstrRet:
                strings.write_string(&env.sb, "ret")
            case TermInstrJeq:
                strings.write_string(&env.sb, "jnz ")
                write_operand(env, it.source)
                strings.write_string(&env.sb, ", @")
                strings.write_int(&env.sb, cast(int)it.dest_eq)
                strings.write_string(&env.sb, ", @")
                strings.write_int(&env.sb, cast(int)it.dest_ne)
        }

        strings.write_string(&env.sb, "\n")
    }

    strings.write_string(&env.sb, "}\n")
}

write_operand :: proc(env: ^QbeEnv, operand: Operand) {
    switch it in operand {
        case Temp:
            strings.write_string(&env.sb, "t")
            strings.write_int(&env.sb, it.num)
        case Constant:
            switch it in it {
                case u8:   strings.write_u64(&env.sb, cast(u64)it)
                case u16:  strings.write_u64(&env.sb, cast(u64)it)
                case u32:  strings.write_u64(&env.sb, cast(u64)it)
                case u64:  strings.write_u64(&env.sb, it)
                case i8:   strings.write_i64(&env.sb, cast(i64)it)
                case i16:  strings.write_i64(&env.sb, cast(i64)it)
                case i32:  strings.write_i64(&env.sb, cast(i64)it)
                case i64:  strings.write_i64(&env.sb, it)
                case f32:  strings.write_f32(&env.sb, it, 'f')
                case f64:  strings.write_f64(&env.sb, it, 'f')
                case bool: strings.write_u64(&env.sb, it ? 1 : 0)
            }
    }
}

run_command :: proc(args: []string) -> bool {
    process, start_err := os.process_start({ command = args, stdout = os.stdout, stderr = os.stderr })
    if start_err != nil {
        os.print_error(os.stderr, start_err, "ERROR")
        return false
    }

    state, wait_err := os.process_wait(process)
    if wait_err != nil {
        os.print_error(os.stderr, wait_err, "ERROR")
        return false
    }

    return state.success && state.exit_code == 0
}
