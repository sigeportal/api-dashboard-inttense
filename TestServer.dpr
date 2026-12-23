program TestServer;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.JSON,
  Horse,
  Horse.Jhonson,
  Horse.CORS,
  Horse.JWT,
  AuthMiddleware in 'src\middlewares\AuthMiddleware.pas',
  UnitConstants in 'src\utils\UnitConstants.pas';

procedure RouteOk(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LJSON: TJSONObject;
begin
  LJSON := TJSONObject.Create;
  LJSON.AddPair('status', 'success');
  LJSON.AddPair('path', Req.RawWebRequest.PathInfo);
  Res.Send<TJSONObject>(LJSON);
end;

procedure Ping(Req: THorseRequest; Res: THorseResponse; Next: TProc);
var
  LJSON: TJSONObject;
begin
  LJSON := TJSONObject.Create;
  LJSON.AddPair('status', 'pong');
  Res.Send<TJSONObject>(LJSON);
end;

begin
  THorse.Use(Jhonson);
  THorse.Use(CORS);

  TAuthMiddleware.RegisterAuthMiddleware;

  THorse.Get('/ping', Ping);
  THorse.Get('/v1/produtos', RouteOk);
  THorse.Get('/v1/produtos/:id', RouteOk);
  THorse.Get('/v1/clientes', RouteOk);
  THorse.Get('/v1/clientes/:id', RouteOk);
  THorse.Get('/v1/clientes/:id/valor-devedor', RouteOk);
  THorse.Get('/v1/dashboard/clientes-cidade', RouteOk);
  THorse.Get('/v1/dashboard/vendas-diarias', RouteOk);
  THorse.Get('/v1/dashboard/despesas-tipo-pagamento', RouteOk);
  THorse.Get('/v1/vendas', RouteOk);
  THorse.Get('/v1/vendas/:id', RouteOk);
  THorse.Get('/v1/os', RouteOk);
  THorse.Get('/v1/movimentacoes', RouteOk);
  THorse.Get('/v1/recebimentos', RouteOk);

  THorse.Listen(Word(9099),
    procedure
    begin
      Writeln('TEST_SERVER_STARTED_ON_9099');
    end);
end.
