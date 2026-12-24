program _1632_ZTTS_GPTSoVITS_Batch;
{ _1632_ZTTS_GPTSoVITS_Batch - zTTS-GPT-SoVITS Batch (Lazarus + FPC + LCL).
  UI is defined in the paired .lfm design file; this program only boots it.
  Command line: --auto  --endpoint=ipc:tts  --shot=<png path> }
{$mode objfpc}{$H+}
{$CODEPAGE UTF8}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  SysUtils, Interfaces, Forms, ZTTSBatch.Form;

var
  ZTTSBatchForm: TZTTSBatchForm;
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.Title := 'SoVITS Character Stage - Roleplay Queue';
  Application.CreateForm(TZTTSBatchForm, ZTTSBatchForm);
  Application.Run;
  ExitCode := GDemoExitCode;
end.