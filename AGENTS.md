# Instructions for AI coding agents

This repo prints photos from Windows: 1, 2 or 4 per sheet, with a window (`Start.bat`) or from the command line. Printing uses the person's real paper and ink and cannot be undone.

## Workflow

1. See the printers and their options: `powershell -NoProfile -ExecutionPolicy Bypass -File photo-print.ps1 -List`
2. Ask which photos, which paper is loaded in the printer, how many per sheet and how many copies.
3. Simulate, which prints nothing: `powershell -NoProfile -ExecutionPolicy Bypass -File photo-print.ps1 "<photo or folder>" -Paper 4x6 -Simulate`
4. Tell the user the printer, the paper, the number of sheets and every line that starts with `!`.
5. After the user confirms, run the same command without `-Simulate`.

For more than one sheet, suggest printing one first, to check the colours and edges.

## Rules

- Never print before the user confirms the number of sheets.
- Always pass `-Simulate`, `-List` or photos. Without them the window opens and waits.
- Do not run the same print command twice because it seems slow: look at the printer's queue first.
- Do not change the printer's driver, port or Windows preferences.

## Editing this repo

- Everything is in `photo-print.ps1`: Windows PowerShell 5.1 and WPF, without dependencies. Save it as UTF-8 **with BOM**, or PowerShell 5.1 breaks the special characters.
- `New-Sheet` draws both the preview and the printout. Change the layout only there.
- `Get-Ticket` asks the driver what it accepts. Do not assume what a printer can do.
- PowerShell ignores case in variable names: `$P` and `$p` are the same variable.
- New text goes in both languages of `$T`.
- Test without printing: `powershell -NoProfile -ExecutionPolicy Bypass -File tests\test.ps1`, then again with `-Lang ro`.
