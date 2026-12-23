unit UnitMovimentacoes.Controller;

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
  TMovimentacoesController = class
  private
    class function DataSetToMovimentacaoJSON(ADataSet: TDataSet): TJSONObject;
  public
    class procedure Router;
    class procedure Get(Req: THorseRequest; Res: THorseResponse);
    class procedure GetContas(Req: THorseRequest; Res: THorseResponse);
    class procedure GetForID(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

{ TMovimentacoesController }

uses
  UnitConnection.Model.Interfaces,
  UnitDatabase,
  UnitFunctions,
  UnitLegacyHelper,
  UnitMovimentacoes.Model,
  UnitConstants;

class function TMovimentacoesController.DataSetToMovimentacaoJSON(ADataSet: TDataSet): TJSONObject;
begin
  Result := TJSONObject.Create;
  try
    Result.AddPair('codigo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('MOV_CODIGO'))));
    Result.AddPair('credito', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('MOV_CREDITO'))));
    Result.AddPair('debito', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('MOV_DEBITO'))));
    Result.AddPair('descricao', TLegacyHelper.SafeFieldString(ADataSet.FindField('MOV_DESCRICAO')));
    Result.AddPair('tipo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('MOV_TIPO'))));
    
    TLegacyHelper.AddSafeDate(Result, 'data', ADataSet.FindField('MOV_DATA'));
    Result.AddPair('saldoant', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('MOV_SALDOANT'))));
    Result.AddPair('con', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('MOV_CON'))));
    
    TLegacyHelper.AddSafeDate(Result, 'datahora', ADataSet.FindField('MOV_DATAHORA'));
    Result.AddPair('ordena', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('MOV_ORDENA'))));
    Result.AddPair('plano', TLegacyHelper.SafeFieldString(ADataSet.FindField('MOV_PLANO')));
    Result.AddPair('nome', TLegacyHelper.SafeFieldString(ADataSet.FindField('MOV_NOME'), TLegacyHelper.SafeFieldString(ADataSet.FindField('MOV_DESCRICAO'))));
    Result.AddPair('cai', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('MOV_CAI'))));
    Result.AddPair('estado', '');
    Result.AddPair('troco', TJSONNumber.Create(0.0));
  except
    Result.Free;
    raise;
  end;
end;

class procedure TMovimentacoesController.Get(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  Query: iQuery;
  Filtros: TStringList;
  WhereList: TStringList;
  ParamName, ParamValue, QueryParams: string;
  StartDateParam, EndDateParam, ConParam: string;
  Limite: Integer;
  Pagina: Integer;
  Pular: Integer;
  SQLBase: string;
  WhereClause: string;
  LResponseJSON: TJSONObject;
  LTotalRegistros: Integer;
begin
  Filtros := TStringList.Create;
  WhereList := TStringList.Create;
  StartDateParam := '';
  EndDateParam := '';
  ConParam := '';
  try
    Query := TDatabase.Query;
    Limite := 10;
    Pagina := 1;

    if Req.Query.ContainsKey('limit') then
      Limite := Req.Query.Items['limit'].ToInteger();
    if Req.Query.ContainsKey('page') then
      Pagina := Req.Query.Items['page'].ToInteger();

    if Pagina < 1 then
      Pagina := 1;
    Pular := (Pagina - 1) * Limite;

    for QueryParams in Req.Query.Dictionary.Keys do
    begin
      ParamName := QueryParams.ToUpper;
      ParamValue := Req.Query.Items[QueryParams].Replace('''', '');

      if (ParamName = 'LIMIT') or (ParamName = 'PAGE') then
        Continue;

      if ParamName = 'SEARCH' then
      begin
        if not ParamValue.IsEmpty then
        begin
          Filtros.Add(Format('(UPPER(MOV_DESCRICAO) LIKE UPPER(%0:s))',
            [QuotedStr('%' + ParamValue + '%')]));
        end;
        Continue;
      end;

      if ParamName = 'STARTDATE' then
      begin
        StartDateParam := ParamValue;
        Continue;
      end;

      if ParamName = 'ENDDATE' then
      begin
        EndDateParam := ParamValue;
        Continue;
      end;

      if ParamName = 'CON' then
      begin
        ConParam := ParamValue;
        Continue;
      end;

      if not ParamValue.IsEmpty then
        Filtros.Add(Format('(UPPER(%s) LIKE UPPER(%s))', [ParamName, QuotedStr('%' + ParamValue + '%')]));
    end;

    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
      WhereList.Add('(MOV_DATA BETWEEN :DATE1 AND :DATE2)');

    if not ConParam.IsEmpty then
      WhereList.Add('MOV_CON = :CON');

    if Filtros.Count > 0 then
      WhereList.Add('(' + String.Join(' AND ', Filtros.ToStringArray) + ')');

    WhereClause := '';
    if WhereList.Count > 0 then
      WhereClause := ' WHERE ' + String.Join(' AND ', WhereList.ToStringArray);

    Query.Clear;
    Query.Add('SELECT COUNT(MOV_CODIGO) AS TOTAL FROM MOVIMENTACOES ' + WhereClause);
    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
    begin
      Query.AddParam('DATE1', StartDateParam);
      Query.AddParam('DATE2', EndDateParam);
    end;
    if not ConParam.IsEmpty then
      Query.AddParam('CON', ConParam.ToInteger);
    Query.Open;

    if not Query.Dataset.IsEmpty then
      LTotalRegistros := Query.Dataset.Fields[0].AsInteger
    else
      LTotalRegistros := 0;

    if Limite > 0 then
      SQLBase := Format('SELECT FIRST %d SKIP %d m.* FROM MOVIMENTACOES m ', [Limite, Pular])
    else
      SQLBase := 'SELECT m.* FROM MOVIMENTACOES m ';

    Query.Clear;
    Query.Add(SQLBase);
    if not WhereClause.IsEmpty then
      Query.Add(WhereClause);
    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
    begin
      Query.AddParam('DATE1', StartDateParam);
      Query.AddParam('DATE2', EndDateParam);
    end;
    if not ConParam.IsEmpty then
      Query.AddParam('CON', ConParam.ToInteger);
    Query.Add('ORDER BY MOV_CODIGO DESC');
    Query.Open;

    aJson := TJSONArray.Create;
    try
      Query.Dataset.First;
      while not Query.Dataset.Eof do
      begin
        aJson.Add(DataSetToMovimentacaoJSON(Query.Dataset));
        Query.Dataset.Next;
      end;

      LResponseJSON := TLegacyHelper.CreatePaginatedResponse(aJson, LTotalRegistros, Pagina, Limite);
      Res.Send<TJSONObject>(LResponseJSON);
    except
      aJson.Free;
      raise;
    end;
  finally
    WhereList.Free;
    Filtros.Free;
  end;
end;

class procedure TMovimentacoesController.GetContas(Req: THorseRequest; Res: THorseResponse);
var
  Query: iQuery;
  LResponseJSON: TJSONObject;
begin
  Query := TDatabase.Query;
  LResponseJSON := TJSONObject.Create;
  try
    try
      Query.Add('SELECT 0 AS CODIGO, ''CAIXA'' AS NOME FROM RDB$DATABASE '
        + ' UNION SELECT CON_CODIGO AS CODIGO, CON_DESCRICAO AS NOME FROM CONTAS '
        + ' ORDER BY 1');
      Query.Open;

      while not Query.Dataset.Eof do
      begin
        LResponseJSON.AddPair(
          TLegacyHelper.SafeFieldString(Query.Dataset.FindField('CODIGO')),
          TLegacyHelper.SafeFieldString(Query.Dataset.FindField('NOME')));
        Query.Dataset.Next;
      end;
    except
      // Caso a tabela CONTAS nao exista ou ocorra erro, mantem ao menos o caixa padrao
      if LResponseJSON.Count = 0 then
        LResponseJSON.AddPair('0', 'CAIXA');
    end;

    Res.Send<TJSONObject>(LResponseJSON);
  except
    LResponseJSON.Free;
    raise;
  end;
end;

class procedure TMovimentacoesController.GetForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  LResponseJSON: TJSONObject;
begin
  id := Req.Params.Items['id'].ToInteger();
  Query := TDatabase.Query;
  Query.Add('SELECT m.* FROM MOVIMENTACOES m WHERE m.MOV_CODIGO = :ID');
  Query.AddParam('ID', id);
  Query.Open;

  if Query.Dataset.IsEmpty then
    Res.Send('').Status(THTTPStatus.NotFound)
  else
  begin
    LResponseJSON := DataSetToMovimentacaoJSON(Query.Dataset);
    Res.Send<TJSONObject>(LResponseJSON);
  end;
end;

class procedure TMovimentacoesController.Router;
begin
  THorse.Group.Prefix('/v1')
    .Route('/movimentacoes').Get(Get)
    .&End
    .Group.Prefix('/v1')
    .Route('/movimentacoes/contas').Get(GetContas)
    .&End
    .Group.Prefix('/v1')
    .Route('/movimentacoes/:id').Get(GetForID)
    .&End;
end;

initialization

Swagger.BasePath('v1').Path('movimentacoes').Tag('Movimentacoes').Get('Lista Todos(as)',
  'Lista todos(as) os(as) Movimentacoes').AddResponse(200, 'Operacao bem Sucedida')
  .Schema(TMovimentacoes).IsArray(True).&End.AddResponse(400)
  .&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('movimentacoes/{id}').Tag('Movimentacoes')
  .Get('Obtem um(a) Movimentacoes').AddParamPath('id',
  'Id do(a) Movimentacoes para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida').Schema(TMovimentacoes)
  .&End.AddResponse(404, 'Movimentacoes nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('movimentacoes/contas').Tag('Movimentacoes')
  .Get('Obtem contas financeiras').AddResponse(200, 'Operacao bem Sucedida')
  .&End.AddResponse(400, 'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End

end.
