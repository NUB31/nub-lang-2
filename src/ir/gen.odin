package ir

import "core:fmt"

Context :: struct {
	funcs: map[string]^Func,

	current_func: ^Func,
	current_block: ^Block,
	tmp_index: int
}

build_program :: proc(ctx: ^Context) -> Program {
	return { funcs = ctx.funcs }
}

begin_func :: proc(ctx: ^Context, name: string) {
	if name in ctx.funcs {
		fmt.panicf("func %v is already defined", name)
	}

	func := new(Func)

	ctx.funcs[name] = func
	ctx.current_func = func
	ctx.tmp_index = 0

	start_block := new(Block)
	func.blocks["start"] = start_block
	ctx.current_block = start_block
}

begin_block :: proc(ctx: ^Context, name: string) {
	if name in ctx.current_func.blocks {
		fmt.panicf("block %v is already defined", name)
	}

	block := new(Block)
	ctx.current_func.blocks[name] = block
	ctx.current_block = block
}

append_instr :: proc(ctx: ^Context, instr: Instr) {
	append(&ctx.current_block.instructions, instr)
}

get_operand_type :: proc(operand: Operand) -> Type {
	switch it in operand {
		case Temp:
			return it.type
		case Constant:
			switch u in it {
				case u8:   return .U8
				case u16:  return .U16
				case u32:  return .U32
				case u64:  return .U64
				case i8:   return .I8
				case i16:  return .I16
				case i32:  return .I32
				case i64:  return .I64
				case f32:  return .F32
				case f64:  return .F64
				case bool: return .Bool
			}
	}

	fmt.panicf("get_operand_type: unable to get operand type %v", operand)
}

next_temp :: proc(ctx: ^Context, type: Type) -> Temp {
	ctx.tmp_index += 1;
	return Temp { num = ctx.tmp_index, type = type }
}

add :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrAdd { dest = dest, left = left, right = right })
	return dest
}

sub :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrSub { dest = dest, left = left, right = right })
	return dest
}

mul :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrMul { dest = dest, left = left, right = right })
	return dest
}

div :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrDiv { dest = dest, left = left, right = right })
	return dest
}

mod :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrMod { dest = dest, left = left, right = right })
	return dest
}

neg :: proc(ctx: ^Context, source: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(source));
	append_instr(ctx, InstrNeg { dest = dest, source = source })
	return dest
}

not :: proc(ctx: ^Context, source: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(source));
	append_instr(ctx, InstrNot { dest = dest, source = source })
	return dest
}

and :: proc(ctx: ^Context, left, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrAnd { dest = dest, left = left, right = right })
	return dest
}

or :: proc(ctx: ^Context, left, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrOr { dest = dest, left = left, right = right })
	return dest
}

xor :: proc(ctx: ^Context, left, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrXor { dest = dest, left = left, right = right })
	return dest
}

shl :: proc(ctx: ^Context, left, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrShl { dest = dest, left = left, right = right })
	return dest
}

shr :: proc(ctx: ^Context, left, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrShr { dest = dest, left = left, right = right })
	return dest
}

cmp_eq :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrCmpEq { dest = dest, left = left, right = right })
	return dest
}

cmp_ne :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrCmpNe { dest = dest, left = left, right = right })
	return dest
}

cmp_lt :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrCmpLt { dest = dest, left = left, right = right })
	return dest
}

cmp_le :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrCmpLe { dest = dest, left = left, right = right })
	return dest
}

cmp_gt :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrCmpGt { dest = dest, left = left, right = right })
	return dest
}

cmp_ge :: proc(ctx: ^Context, left: Operand, right: Operand) -> Temp {
	dest := next_temp(ctx, get_operand_type(left));
	append_instr(ctx, InstrCmpGe { dest = dest, left = left, right = right })
	return dest
}

jmp :: proc(ctx: ^Context, dest: string) {
	ctx.current_block.terminator = TermInstrJmp { dest = dest }
}

jeq :: proc(ctx: ^Context, source: Operand, dest_eq: string, dest_ne: string) {
	ctx.current_block.terminator = TermInstrJeq { source = source, dest_eq = dest_eq, dest_ne = dest_ne }
}

ret :: proc(ctx: ^Context) {
	ctx.current_block.terminator = TermInstrRet {}
}

call :: proc(ctx: ^Context, func: string) {
	append_instr(ctx, InstrCall { func = func })
}

print :: proc(ctx: ^Context, source: Operand) {
	append_instr(ctx, InstrPrint { source = source })
}
