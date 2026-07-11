package parser

import "core:fmt"

DiagnosticSeverity :: enum {
    Info,
    Warning,
    Error,
}

DiangosticFileInfo :: struct {
    name: string,
    start_index: int,
    end_index: int,
}

Diagnostic :: struct {
    message: string,
    severity: DiagnosticSeverity,
    file_info: Maybe(DiangosticFileInfo)
}

make_diagnostic :: proc(severity: DiagnosticSeverity, message: string, file_info: Maybe(DiangosticFileInfo)) -> Diagnostic {
    return {
        message = message,
        severity = severity,
        file_info = file_info,
    }
}
