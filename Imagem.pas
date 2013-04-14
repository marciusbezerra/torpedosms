unit Imagem;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons, ExtCtrls;

type
  TFormImagem = class(TForm)
    Label1: TLabel;
    EditSenha: TEdit;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    PanelFoto: TPanel;
    Pic: TImage;
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    procedure Dimensiona;
  end;

var
  FormImagem: TFormImagem;

implementation

{$R *.dfm}

procedure TFormImagem.BitBtn1Click(Sender: TObject);
begin
  if Trim(EditSenha.Text) = '' then begin
    Application.MessageBox(pchar('A senha é necessária.'),
      pchar(Caption),mb_iconinformation);
    EditSenha.SetFocus;
  end else
    ModalResult := mrOk;
end;

procedure TFormImagem.Dimensiona;
var
  a, l: Integer;
  r   : Real;
begin
  if Pic.Picture.Height = 0 then exit;
  a := Pic.Picture.Height;
  l := Pic.Picture.Width;
  if a >= l then
  begin
    r := a / l;
    Pic.Height := PanelFoto.Height;
    Pic.Width := trunc(Pic.Height / r);
    Pic.Top := 0;
    Pic.Left := trunc((PanelFoto.Width - Pic.Width) / 2);
  end
  else
  begin
    r:= l / a;
    Pic.Width := PanelFoto.Width;
    Pic.Height := trunc(Pic.Width / r);
    Pic.Left := 0;
    Pic.Top := trunc((PanelFoto.Height - Pic.Height) / 2);
  end;
  Pic.Refresh;
end;

end.
