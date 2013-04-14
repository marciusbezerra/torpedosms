unit Main;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, IdBaseComponent, IdComponent, IdTCPConnection,
  IdTCPClient, IdHTTP, IdAntiFreezeBase, IdAntiFreeze,
  ExtCtrls, pngimage, ComCtrls, idGlobal, WinSkinData;

type
  TFormMain = class(TForm)
    IdAntiFreeze1: TIdAntiFreeze;
    HT: TIdHTTP;
    Panel1: TPanel;
    Panel2: TPanel;
    Panel3: TPanel;
    MemoMsg: TMemo;
    Button1: TButton;
    PanelNumMsgs: TPanel;
    Label1: TLabel;
    EditNome: TEdit;
    SB: TStatusBar;
    Button2: TButton;
    Button3: TButton;
    SkinData1: TSkinData;
    procedure Button1Click(Sender: TObject);
    procedure htWorkEnd(Sender: TObject; AWorkMode: TWorkMode);
    function MostraImagem(var Senha: String): Boolean;
    function EnviaMsg(Msg: String): Integer;
    procedure MemoMsgChange(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure EditNomeChange(Sender: TObject);
    procedure HTStatus(axSender: TObject; const axStatus: TIdStatus;
      const asStatusText: String);
  private
    Cookie: String;
    Cont: Integer;
    procedure CalculaTamMsg;
  public
    { Public declarations }
  end;

var
  FormMain: TFormMain;

implementation

uses
  StrUtils, Imagem;

{$R *.dfm}

procedure TFormMain.Button1Click(Sender: TObject);
var
  TamMax, i, Ret: Integer;
  TextoEnviar: String;
begin
  EditNome.Text := Trim(EditNome.Text);
  MemoMsg.Text := Trim(MemoMsg.Text);
  if (EditNome.Text = '') or (MemoMsg.Text = '') then begin
    Application.MessageBox(pchar('É necessário digitar ' +
      'seu nome e a mensagem.'), pchar(Caption),mb_iconinformation);
    MemoMsg.SetFocus;
    Abort;
  end;
  Cont := 0;
  TamMax := 151 - (Length(EditNome.Text) + 5);
  TextoEnviar := '';
  for i := 1 to Length(MemoMsg.Text) do begin
    TextoEnviar := TextoEnviar + MemoMsg.Text[i];
    if (i mod TamMax) = 0 then begin
      if i < Length(MemoMsg.Text) then begin
        Inc(Cont);
        Ret := EnviaMsg(TextoEnviar + '...');
        case Ret of
          0: Abort;
          -1:
          begin
            Application.MessageBox(pchar('Não foi possível enviar, ' +
              'talvez o servidor SMS esteja em manutenção.'),
              pchar(Caption),mb_iconinformation);
            Abort;
          end;
        end;
      end;
      TextoEnviar := '';
    end;
  end;
  if Trim(TextoEnviar) <> '' then begin
    Inc(Cont);
    Ret := EnviaMsg(TextoEnviar);
    case Ret of
      0: Abort;
      -1:
      begin
        Application.MessageBox(pchar('Não foi possível enviar, ' +
          'talvez o servidor SMS esteja em manutenção.'),
          pchar(Caption),mb_iconinformation);
        Abort;
      end;
    end;
  end;

  Application.MessageBox(pchar('A Mensagem foi encaminhada.'),
    pchar(Caption),mb_iconinformation);
end;

procedure TFormMain.htWorkEnd(Sender: TObject; AWorkMode: TWorkMode);
var
  PosVirgula: Integer;
begin
  SB.SimpleText := ht.ResponseText;
  if (Cookie = '') and
    (Trim(HT.Response.ExtraHeaders.Values['Set-Cookie']) <> '') then begin
    Cookie := Trim(HT.Response.ExtraHeaders.Values['Set-Cookie']);
    PosVirgula := Pos(';',Cookie);
    if PosVirgula > 0 then
      Cookie := Trim(LeftStr(Cookie,PosVirgula-1))
    else
      Cookie := Trim(Cookie);
  end;
end;

function TFormMain.MostraImagem(var Senha: String): Boolean;
var
  PosVirgula:integer;
  m: TmemoryStream;
  png: TPNGObject;
begin
  png := TPNGObject.Create;
  m := TmemoryStream.Create;
  Senha := '';
  try
    try
      if HT.Connected then HT.Disconnect;
      HT.Request.Clear;
      HT.Connect;
      m.Clear;

      //*** CONECTANDO O SITE... ***
      HT.Request.Accept := '*/*';
      HT.Request.AcceptLanguage := 'pt-br';
      HT.Request.AcceptEncoding := 'gzip, deflate';
      HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
      HT.Request.Connection := 'Keep-Alive';
      HT.Get('/');

      //*** CHAMANDO O ÍNDICE... ***
      HT.Request.Accept := 'image/gif, image/x-xbitmap, image/jpeg, image/pjpeg, application/x-shockwave-flash, application/vnd.ms-excel, application/msword, */*';
      HT.Request.AcceptLanguage := 'pt-br';
      HT.Request.AcceptEncoding:= 'gzip, deflate';
      HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
      HT.Request.Connection := 'Keep-Alive';
      HT.Get('/portal2/site/home/index.jsp');

      //*** FAZENDO O LOGIN... ***
      HT.Request.Accept := 'image/gif, image/x-xbitmap, image/jpeg, image/pjpeg, application/x-shockwave-flash, application/vnd.ms-excel, application/msword, */*';
      HT.Request.Referer := 'http://www.oi.com.br/portal2/site/home/index.jsp';
      HT.Request.AcceptLanguage := 'pt-br';
      HT.Request.AcceptEncoding := 'gzip, deflate';
      HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
      HT.Request.Connection := 'Keep-Alive';
      HT.Request.ExtraHeaders.Text := 'Cookie: ' + Cookie;
      HT.Get('/portal2/site/home/login.jsp?corbase=mar');

      //*** CHAMANDO O INDEX2... ***
      HT.Request.Accept := 'image/gif, image/x-xbitmap, image/jpeg, image/pjpeg, application/x-shockwave-flash, application/vnd.ms-excel, application/msword, */*';
      HT.Request.Referer := 'http://www.oi.com.br/portal2/site/home/index.jsp';
      HT.Request.AcceptLanguage := 'pt-br';
      HT.Request.AcceptEncoding := 'gzip, deflate';
      HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
      HT.Request.Connection := 'Keep-Alive';
      HT.Request.ExtraHeaders.Text := 'Cookie: ' + Cookie;
      HT.Get('/portal2/site/home/index2.jsp?corbase=mar');

      //*** CHAMANDO AS LETRINHAS... ***
      HT.Request.Accept := '*/*';
      HT.Request.AcceptLanguage := 'pt-br';
      HT.Request.AcceptEncoding := 'gzip, deflate';
      HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
      HT.Request.Connection := 'Keep-Alive';
      HT.Request.ExtraHeaders.Text := 'Cookie: ' + Cookie;
      HT.Get('/portal2/site/oipessoal/imgauth/digitimg.jsp');

      //*** PEGANDO A IMAGEM DAS LETRAS... ***
      HT.Request.Accept := '*/*';
      //HT.Request.Accept := 'text/html, */*';
      HT.Request.Referer := 'http://www.oi.com.br/portal2/site/oipessoal/imgauth/digitimg.jsp'; //Não tinha
      HT.Request.AcceptLanguage := 'pt-br'; //Não tinha
      HT.Request.AcceptEncoding := 'gzip, deflate'; //Não tinha
      HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
      //HT.Request.UserAgent := 'Mozilla/3.0 (compatible; Indy Library)';
      HT.Request.Connection := 'Keep-Alive'; //Não tinha
      HT.Request.ExtraHeaders.Text := 'Cookie: ' + Cookie;
      HT.Get('/portal2/site/oipessoal/imgauth/imagemsms',m);
      m.position := 0;
      png.LoadFromStream(m);

      //*** MOSTRANDO A IMAGEM... ***
      with TFormImagem.Create(Self) do begin
        Pic.Picture.Assign(png);
        Dimensiona;
        try
          Caption := IntToStr(Cont) + 'ª Mensagem: Senha';
          if ShowModal = mrOk then begin
            Senha := Trim(EditSenha.Text);
            Result := True;
          end else
            Result := False;
        finally
          Free;
        end;
      end;
    finally
      png.Free;
      m.Free;
    end;
    
  except
    on e: Exception do begin
      Result := False;
      HT.Disconnect;
      Application.MessageBox(pchar('Não foi possível enviar, ' +
        'talvez o servidor SMS esteja em manutenção.'#13#10 +
        'Mensagem: ' + e.Message),
        pchar(Caption),mb_iconinformation);
      MemoMsg.Text := 'Marcius, a mensagem de erro foi: ' + E.Message;
    end;
  end;
end;

function TFormMain.EnviaMsg(Msg: String): Integer;
var
  Sn: String;
begin
// 1 - Enviada
// 0 - Cancelado
// -1 - Erro
  if MostraImagem(Sn) then begin
    try
      try
        Result := 1;
        try
          //*** TENTATIVA DE ENVIO... ***
          HT.Request.Accept := 'image/gif, image/x-xbitmap, image/jpeg, image/pjpeg, application/x-shockwave-flash, application/vnd.ms-excel, application/msword, */*';
          HT.Request.Referer := 'http://www.oi.com.br/portal2/site/home/index2.jsp?corbase=mar';
          HT.Request.AcceptLanguage := 'pt-br';
          HT.Request.AcceptEncoding := 'gzip, deflate';
          HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
          HT.Request.Connection := 'Keep-Alive';
          HT.Request.ExtraHeaders.Text := 'Cookie: ' + Cookie;
          HT.GET('/portal2/site/oipessoal/send_sms.jsp?imgcod=' + Sn + '&urlfrom=..%2Fhome%2Findex2.jsp%3Fcorbase%3Dmar&ddd=88&numero=88063049&texto=' + URLEncode(Msg) + '&ass=' + URLEncode(EditNome.Text) + '&lentxt=' + IntToStr(151 - length(EditNome.Text+Msg)));
        except
          try
            //*** SE O SITE NÃO FOI MOVIDO, TENTA DE NOVO... ****
            if Trim(HT.Response.Location) = '' then
              Result := EnviaMsg(Msg)
            else begin
              //*** SE FOI MOVIDO, ENVIA PARA A NOVA LOCALIZAÇÃO... ***
              HT.Request.Accept := 'image/gif, image/x-xbitmap, image/jpeg, image/pjpeg, application/x-shockwave-flash, application/vnd.ms-excel, application/msword, */*';
              HT.Request.Referer := 'http://www.oi.com.br/portal2/site/home/index2.jsp?corbase=mar';
              HT.Request.AcceptLanguage := 'pt-br';
              HT.Request.AcceptEncoding := 'gzip, deflate';
              HT.Request.UserAgent := 'Mozilla/4.0 (compatible; MSIE 6.0; Windows NT 5.0)';
              HT.Request.Connection := 'Keep-Alive';
              HT.Request.ExtraHeaders.Text := 'Cookie: ' + Cookie;
              HT.Get(StringReplace(HT.Response.Location,'http://' + HT.Host,'',[rfIgnoreCase]));
            end;
          except
            Result := -1;
          end;
        end;
        finally
          HT.Disconnect;
        end;
    except
      Result := -1;
    end;
  end else
    Result := 0;
  if HT.Connected then HT.Disconnect;
end;

procedure TFormMain.CalculaTamMsg;
var
  TamMax, NumMsgs: Integer;
  NumMsgReal: Double;
begin
  if ((Length(Trim(EditNome.Text) +
    Trim(MemoMsg.Text))) = 0) then
    PanelNumMsgs.Caption := 'Nada escrito, nenhuma mensagem'
  else begin
    TamMax := 151 - (Length(EditNome.Text) + 5);
    NumMsgReal := Length(MemoMsg.Text) / TamMax;
    if Frac(NumMsgReal) > 0 then
      NumMsgs := trunc(NumMsgReal) + 1
    else
      NumMsgs := trunc(NumMsgReal);
    PanelNumMsgs.Caption := 'Você escreveu ' +
      IntToStr(Length(Trim(EditNome.Text) + Trim(MemoMsg.Text))) +
      ' caractere(s), para ' + IntToStr(NumMsgs) + ' mensagem(ns)';
  end;
end;

procedure TFormMain.MemoMsgChange(Sender: TObject);
begin
  CalculaTamMsg;
end;

procedure TFormMain.Button2Click(Sender: TObject);
begin
  Close;
end;

procedure TFormMain.Button3Click(Sender: TObject);
begin
  ShowMessage('Por Marcius C. Bezerra'#13#10 +
    '-----------------------------'#13#10 +
    'marciusbezerra@hotmail.com'#13#10 +
    '(88) 614-8111 / 8806-3049');
end;

procedure TFormMain.EditNomeChange(Sender: TObject);
begin
  CalculaTamMsg;
end;

procedure TFormMain.HTStatus(axSender: TObject; const axStatus: TIdStatus;
  const asStatusText: String);
begin
  case axStatus of
    hsResolving: SB.SimpleText := 'Resolvendo o host (' + asStatusText + ')...';
    hsConnecting: SB.SimpleText := 'Conectando, aguarde (' + asStatusText + ')...';
    hsConnected: SB.SimpleText := 'Conectado (' + asStatusText + ')';
    hsDisconnecting: SB.SimpleText := 'Desconectando (' + asStatusText + ')...';
    hsDisconnected: SB.SimpleText := 'Pronto';
  end;
end;

end.
