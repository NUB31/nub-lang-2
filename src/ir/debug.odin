package ir

import "core:fmt"

dump_program :: proc(program: ^Program) {
    for name, &func in program.funcs {
        dump_func(name, &func)
        fmt.println()
    }
}

dump_func :: proc(name: string, func: ^Func) {
    fmt.printfln("%v()", name)

    for &block, block_index in func.blocks {
        dump_block(auto_cast block_index, &block)
    }
}

@(private)
dump_block :: proc(block_index: BlockIndex, block: ^Block) {
    fmt.printfln("  b%v:", block_index)
    for instr in block.instructions {
        dump_instr(instr)
    }

    dump_terminator(block.terminator)
}

@(private)
dump_instr :: proc(instr: Instr) {
    switch it in instr {
        case InstrAdd:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = add ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrSub:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = sub ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrMul:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = mul ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrDiv:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = div ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrMod:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = mod ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrNeg:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = neg ")
            write_temp(it.source)
        case InstrNot:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = not ")
            write_temp(it.source)
        case InstrAnd:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = and ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrOr:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf("or =  ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrXor:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = xor ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrShl:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = shl ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrShr:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = shr ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCmpEq:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = cmpeq ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCmpNe:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = cmpne ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCmpLt:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = cmplt ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCmpLe:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = cmple ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCmpGt:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = cmpgt ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCmpGe:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = cmpge ")
            write_temp(it.left)
            fmt.printf(" ")
            write_temp(it.right)
        case InstrCall:
            fmt.printf("    call %v", it.func)
        case InstrCopy:
            fmt.printf("    ")
            write_temp(it.dest)
            fmt.printf(" = copy %v", it.value)
        case InstrPrint:
            fmt.printf("    print ")
            write_temp(it.source)
    }

    fmt.println()
}

@(private)
dump_terminator :: proc(terminator: TermInstr) {
    switch it in terminator {
        case TermInstrJmp:
            fmt.printf("    jmp b%v", it.dest)
        case TermInstrRet:
            fmt.printf("    ret")
        case TermInstrJeq:
            fmt.printf("    jeq ")
            write_temp(it.source)
            fmt.printf(" b%v", it.dest_eq)
            fmt.printf(" b%v", it.dest_ne)
    }

    fmt.println()
}

@(private)
write_temp :: proc(temp: Temp) {
    fmt.printf("t%v", temp.num)
}
