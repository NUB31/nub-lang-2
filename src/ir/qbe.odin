package ir

import "core:os"
import "core:fmt"
import "core:strings"

QbeEnv :: struct {
    sb: strings.Builder,
}

qbe_emit :: proc(program: ^Program) {
    env: QbeEnv

    for name, &func in program.funcs {
        qbe_emit_func(&env, name, &func)
        qbe_write_newline(&env)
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

qbe_emit_func :: proc(env: ^QbeEnv, name: string, func: ^Func) {
    if len(func.blocks) <= 0 {
        fmt.panicf("emit_func: func must have at least one block")
    }

    strings.write_string(&env.sb, "export function $")
    strings.write_string(&env.sb, name)
    strings.write_string(&env.sb, "() {\n")
    strings.write_string(&env.sb, "@start\n")
    strings.write_string(&env.sb, "    jmp @b0\n")

    for block, i in func.blocks {
        qbe_write_label(env, cast(BlockIndex)i)
        qbe_write_newline(env)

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
                case InstrCopy:
                    qbe_write_temp(env, it.dest)
                    strings.write_string(&env.sb, " =l copy ")
                    strings.write_u64(&env.sb, it.value)
                case InstrPrint:
                    panic("print: not implemented")
            }

            qbe_write_newline(env)
        }

        strings.write_string(&env.sb, "    ")

        switch it in block.terminator {
            case TermInstrJmp:
                strings.write_string(&env.sb, "jmp ")
                qbe_write_label(env, it.dest)
            case TermInstrRet:
                strings.write_string(&env.sb, "ret")
            case TermInstrJeq:
                strings.write_string(&env.sb, "jnz ")
                qbe_write_temp(env, it.source)
                qbe_write_seperator(env)
                qbe_write_label(env, it.dest_eq)
                qbe_write_seperator(env)
                qbe_write_label(env, it.dest_ne)
        }

        qbe_write_newline(env)
    }

    strings.write_string(&env.sb, "}\n")
}

qbe_write_temp :: proc(env: ^QbeEnv, temp: Temp) {
    strings.write_string(&env.sb, "%t")
    strings.write_int(&env.sb, temp.num)
}

qbe_write_label :: proc(env: ^QbeEnv, i: BlockIndex) {
    strings.write_string(&env.sb, "@b")
    strings.write_int(&env.sb, cast(int)i)
}

qbe_write_seperator :: proc(env: ^QbeEnv) {
    strings.write_string(&env.sb, ", ")
}

qbe_write_newline :: proc(env: ^QbeEnv) {
    strings.write_string(&env.sb, "\n")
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
