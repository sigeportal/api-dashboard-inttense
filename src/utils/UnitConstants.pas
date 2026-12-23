unit UnitConstants;

interface

uses System.SysUtils;

type
  TAPIError = class
  private
    Ferror: string;
  public
    property error: string read Ferror write Ferror;
  end;

  TConstants = class
  const
    URL_AUTENTICACAO = 'https://servidor-auth-dash-fboxwqyjfq-rj.a.run.app';
//    URL_AUTENTICACAO = 'http://127.0.0.1:3333';
    JWT_SECRET = 'Portal@3694_05557971000150';
  public
    class function BancoDados: string;
    class function BancoDadosCharset: string;
  end;

implementation

uses System.StrUtils;

class function TConstants.BancoDados: string;
begin
  Result := GetEnvironmentVariable('CAMINHO_BD');
  if Result.IsEmpty then
    Result := 'D:\DADOS\INTTENSE.FDB';
end;

class function TConstants.BancoDadosCharset: string;
begin
  Result := GetEnvironmentVariable('FIREBIRD_CHARSET');
  if Result.IsEmpty then
    Result := 'WIN1252';
end;

end.
