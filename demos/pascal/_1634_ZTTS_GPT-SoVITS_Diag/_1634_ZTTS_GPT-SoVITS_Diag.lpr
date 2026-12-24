program _1634_ZTTS_GPTSoVITS_Diag;
{ _1634_ZTTS_GPTSoVITS_Diag - zTTS-GPT-SoVITS Diagnostics (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSDiag.Form;

var
  ZTTSDiagForm: TZTTSDiagForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'zTTS-GPT-SoVITS Diagnostics';
  Application.CreateForm(TZTTSDiagForm, ZTTSDiagForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.