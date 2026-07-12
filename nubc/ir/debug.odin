package ir

import "core:fmt"

ir_dump_program :: proc(program: ^Program) {
    for name, &func in program.funcs {
        ir_dump_func(name, &func)
        fmt.println()
    }
}

@(private)
ir_dump_func :: proc(name: string, func: ^Func) {
    fmt.printfln("func %v() {{", name)

    for &block, block_index in func.blocks {
        ir_dump_block(auto_cast block_index, &block)
    }

    fmt.println("}")
}

@(private)
ir_dump_block :: proc(block_index: BlockIndex, block: ^Block) {
    fmt.printfln("  b%v:", block_index)
    for instr in block.instructions {
        ir_dump_instr(instr)
    }

    ir_dump_terminator(block.terminator)
}

@(private)
ir_dump_instr :: proc(instr: Instr) {
    fmt.print("    ")

    switch it in instr {
        case InstrAdd:   ir_dump_write_instruction(it.dest, "add", it.left, it.right)
        case InstrSub:   ir_dump_write_instruction(it.dest, "sub", it.left, it.right)
        case InstrMul:   ir_dump_write_instruction(it.dest, "mul", it.left, it.right)
        case InstrDiv:   ir_dump_write_instruction(it.dest, "div", it.left, it.right)
        case InstrMod:   ir_dump_write_instruction(it.dest, "mod", it.left, it.right)
        case InstrNeg:   ir_dump_write_instruction(it.dest, "neg", it.source)
        case InstrNot:   ir_dump_write_instruction(it.dest, "not", it.source)
        case InstrAnd:   ir_dump_write_instruction(it.dest, "and", it.left, it.right)
        case InstrOr:    ir_dump_write_instruction(it.dest, "or", it.left, it.right)
        case InstrXor:   ir_dump_write_instruction(it.dest, "xor", it.left, it.right)
        case InstrShl:   ir_dump_write_instruction(it.dest, "shl", it.left, it.right)
        case InstrShr:   ir_dump_write_instruction(it.dest, "shr", it.left, it.right)
        case InstrCmpEq: ir_dump_write_instruction(it.dest, "cmpeq", it.left, it.right)
        case InstrCmpNe: ir_dump_write_instruction(it.dest, "cmpne", it.left, it.right)
        case InstrCmpLt: ir_dump_write_instruction(it.dest, "cmplt", it.left, it.right)
        case InstrCmpLe: ir_dump_write_instruction(it.dest, "cmple", it.left, it.right)
        case InstrCmpGt: ir_dump_write_instruction(it.dest, "cmpgt", it.left, it.right)
        case InstrCmpGe: ir_dump_write_instruction(it.dest, "cmpge", it.left, it.right)
        case InstrCall:
            fmt.printf("call ")
            ir_dump_write_operand(it.func)
            for parameter in it.parameters {
                fmt.printf(" ")
                ir_dump_write_operand(parameter)
            }
    }

    fmt.println()
}

@(private)
ir_dump_terminator :: proc(terminator: TermInstr) {
    fmt.print("    ")

    switch it in terminator {
        case TermInstrJmp:
            fmt.printf("jmp b%v", it.dest)
        case TermInstrRet:
            fmt.print("ret")
        case TermInstrJeq:
            fmt.print("jeq ")
            ir_dump_write_operand(it.source)
            fmt.printf(", b%v, b%v", it.dest_eq, it.dest_ne)
    }

    fmt.println()
}

@(private)
ir_dump_write_instruction :: proc(dest: Maybe(OperandTemp), instruction: string, args: ..Operand) {
    if dest_val, ok := dest.(OperandTemp); ok {
        fmt.printf("t%v = ", dest_val.num)
    }

    fmt.print(instruction)

    if (len(args) > 0) {
        ir_dump_write_operand(args[0])
        fmt.print(" ")

        for arg in args[1:] {
            fmt.print(", ")
            ir_dump_write_operand(arg)

        }
    }
}

@(private)
ir_dump_write_operand :: proc(operand: Operand) {
    switch it in operand {
        case OperandTemp:
            fmt.printf("t%v", it.num)
        case OperandConst:
            fmt.printf("%v", it)
        case OperandFunc:
            fmt.printf("%v", it.name)
    }
}
