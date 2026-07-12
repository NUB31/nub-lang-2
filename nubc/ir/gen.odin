package ir

import "core:fmt"

BlockIndex :: distinct int

Context :: struct {
    program: Program,
    current_func: string,
    current_block_index: BlockIndex,
    tmp_index: int
}

begin_func :: proc(ctx: ^Context, name: string) {
    if name in ctx.program.funcs {
        fmt.panicf("func %v is already defined", name)
    }

    ctx.program.funcs[name] = {}
    ctx.current_func = name
    ctx.tmp_index = 0

    start_block := add_block(ctx)
    set_active_block(ctx, start_block)
}

add_block :: proc(ctx: ^Context) -> BlockIndex {
    func := &ctx.program.funcs[ctx.current_func]
    block_index: BlockIndex = auto_cast len(func.blocks)
    append(&func.blocks, Block {})
    return block_index
}

set_active_block :: proc(ctx: ^Context, block_index: BlockIndex) {
    ctx.current_block_index = block_index
}

append_instr :: proc(ctx: ^Context, instr: Instr) {
    func := &ctx.program.funcs[ctx.current_func]
    block := &func.blocks[ctx.current_block_index]
    append(&block.instructions, instr)
}

set_terminator :: proc(ctx: ^Context, terminator: TermInstr) {
    func := &ctx.program.funcs[ctx.current_func]
    block := &func.blocks[ctx.current_block_index]

    if block.terminator != nil {
        fmt.panicf("set_terminator: block %v already has a terminator", ctx.current_block_index)
    }

    block.terminator = terminator
}

is_current_block_terminated :: proc(ctx: ^Context) -> bool {
    func := &ctx.program.funcs[ctx.current_func]
    block := &func.blocks[ctx.current_block_index]
    return block.terminator != nil
}

next_temp :: proc(ctx: ^Context, type: Type) -> OperandTemp {
    defer ctx.tmp_index += 1
    return OperandTemp { num = ctx.tmp_index, type = type }
}

add :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrAdd { dest = dest, left = left, right = right })
    return dest
}

sub :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrSub { dest = dest, left = left, right = right })
    return dest
}

mul :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrMul { dest = dest, left = left, right = right })
    return dest
}

div :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrDiv { dest = dest, left = left, right = right })
    return dest
}

mod :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrMod { dest = dest, left = left, right = right })
    return dest
}

neg :: proc(ctx: ^Context, source: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(source))
    append_instr(ctx, InstrNeg { dest = dest, source = source })
    return dest
}

not :: proc(ctx: ^Context, source: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(source))
    append_instr(ctx, InstrNot { dest = dest, source = source })
    return dest
}

and :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrAnd { dest = dest, left = left, right = right })
    return dest
}

or :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrOr { dest = dest, left = left, right = right })
    return dest
}

xor :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrXor { dest = dest, left = left, right = right })
    return dest
}

shl :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrShl { dest = dest, left = left, right = right })
    return dest
}

shr :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrShr { dest = dest, left = left, right = right })
    return dest
}

cmp_eq :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrCmpEq { dest = dest, left = left, right = right })
    return dest
}

cmp_ne :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrCmpNe { dest = dest, left = left, right = right })
    return dest
}

cmp_lt :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrCmpLt { dest = dest, left = left, right = right })
    return dest
}

cmp_le :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrCmpLe { dest = dest, left = left, right = right })
    return dest
}

cmp_gt :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrCmpGt { dest = dest, left = left, right = right })
    return dest
}

cmp_ge :: proc(ctx: ^Context, left: Operand, right: Operand) -> OperandTemp {
    dest := next_temp(ctx, get_operand_type(left))
    append_instr(ctx, InstrCmpGe { dest = dest, left = left, right = right })
    return dest
}

call :: proc(ctx: ^Context, func: Operand, parameters: [dynamic]Operand) {
    append_instr(ctx, InstrCall { func = func, parameters = parameters })
}

jmp :: proc(ctx: ^Context, dest: BlockIndex) {
    set_terminator(ctx, TermInstrJmp { dest = dest })
}

jeq :: proc(ctx: ^Context, source: Operand, dest_eq: BlockIndex, dest_ne: BlockIndex) {
    set_terminator(ctx, TermInstrJeq { source = source, dest_eq = dest_eq, dest_ne = dest_ne })
}

ret :: proc(ctx: ^Context) {
    set_terminator(ctx, TermInstrRet {})
}
