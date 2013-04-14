program Torpedo;

uses
  Forms,
  Main in 'Main.pas' {FormMain},
  Imagem in 'Imagem.pas' {FormImagem};

{$R *.res}

begin
  Application.Initialize;
  Application.Title := 'SMS Oi! Para o Marcius';
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
