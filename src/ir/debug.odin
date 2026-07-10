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
            dump_operand(it.dest)
            fmt.printf(" = add ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrSub:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = sub ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrMul:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = mul ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrDiv:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = div ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrMod:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = mod ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrNeg:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = neg ")
            dump_operand(it.source)
        case InstrNot:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = not ")
            dump_operand(it.source)
        case InstrAnd:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = and ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrOr:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf("or =  ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrXor:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = xor ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrShl:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = shl ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrShr:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = shr ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCmpEq:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = cmpeq ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCmpNe:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = cmpne ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCmpLt:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = cmplt ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCmpLe:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = cmple ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCmpGt:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = cmpgt ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCmpGe:
            fmt.printf("    ")
            dump_operand(it.dest)
            fmt.printf(" = cmpge ")
            dump_operand(it.left)
            fmt.printf(" ")
            dump_operand(it.right)
        case InstrCall:
            fmt.printf("    call %v", it.func)
        case InstrPrint:
            fmt.printf("    print ")
            dump_operand(it.source)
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
            dump_operand(it.source)
            fmt.printf(" b%v", it.dest_eq)
            fmt.printf(" b%v", it.dest_ne)
    }

    fmt.println()
}

@(private)
dump_operand :: proc(operand: Operand) {
    switch it in operand {
        case Temp:
            fmt.printf("t%v", it.num)
        case Constant:
            fmt.printf("%v", it)
    }
}
