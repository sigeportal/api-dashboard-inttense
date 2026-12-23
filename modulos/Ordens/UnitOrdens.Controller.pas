unit UnitOrdens.Controller;

interface

uses
  Horse,
  Horse.Commons,
  Horse.GBSwagger,
  Classes,
  SysUtils,
  System.Json,
  Data.DB;

type
  TOrdensController = class
  public
    class procedure Router;
    class procedure Get(Req: THorseRequest; Res: THorseResponse);
    class procedure GetForID(Req: THorseRequest; Res: THorseResponse);
    class procedure GetResumoForID(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

{ TOrdensController }

uses
  UnitLegacyHelper,
  UnitOrdens.Model,
  UnitConstants;

class procedure TOrdensController.Router;
begin
  THorse.Group
        .Prefix('/v1')
        .Route('/os')
          .Get(Get)
        .&End
        .Group
        .Prefix('/v1')
        .Route('/os/:id/resumo')
          .Get(GetResumoForID)
        .&End
        .Group
        .Prefix('/v1')
        .Route('/os/:id')
          .Get(GetForID)
        .&End
end;

class procedure TOrdensController.Get(Req: THorseRequest; Res: THorseResponse);
var
  Limite: Integer;
  Pagina: Integer;
  LResponseJSON: TJSONObject;
begin
  Limite := 10;
  Pagina := 1;

  if Req.Query.ContainsKey('limit') then
    Limite := Req.Query.Items['limit'].ToInteger();

  if Req.Query.ContainsKey('page') then
    Pagina := Req.Query.Items['page'].ToInteger();

  if Pagina < 1 then
    Pagina := 1;

  // No banco legado MAISMOVEIS.GDB nao existem ordens de servico
  // Retorna envelope com lista vazia para manter compatibilidade com o dashboard
  LResponseJSON := TLegacyHelper.CreateEmptyPaginatedResponse(Pagina, Limite);
  Res.Send<TJSONObject>(LResponseJSON);
end;

class procedure TOrdensController.GetForID(Req: THorseRequest; Res: THorseResponse);
begin
  // No banco legado nao existem OS
  Res.Send('').Status(THTTPStatus.NotFound);
end;

class procedure TOrdensController.GetResumoForID(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
begin
  aJson := TJSONArray.Create;
  Res.Send<TJSONArray>(aJson);
end;

initialization

Swagger
  .BasePath('v1')
  .Path('os')
    .Tag('Ordens')
    .Get('Lista Todas', 'Lista todas as Ordens de Servico')
      .AddResponse(200, 'Operacao bem Sucedida')
        .Schema(TOrdens)
        .IsArray(True)
      .&End
      .AddResponse(400)
      .&End
      .AddResponse(500)
      .&End
    .&End
  .&End
  .BasePath('v1')
  .Path('os/{id}')
    .Tag('Ordens')
    .Get('Obtem uma Ordem', 'Obtem uma Ordem de Servico')
      .AddParamPath('id', 'Id da Ordem')
        .Required(True)
        .Schema(SWAG_INTEGER)
      .&End
      .AddResponse(200, 'Operacao bem Sucedida')
        .Schema(TOrdens)
      .&End
      .AddResponse(404, 'Nao encontrada')
      .&End
    .&End
  .&End
  .BasePath('v1')
  .Path('os/{id}/resumo')
    .Tag('Ordens')
    .Get('Obtem parcelas da OS', 'Obtem parcelas de uma OS')
      .AddParamPath('id', 'Id da Ordem')
        .Required(True)
        .Schema(SWAG_INTEGER)
      .&End
      .AddResponse(200, 'Operacao bem Sucedida')
      .&End
    .&End
  .&End;

end.
