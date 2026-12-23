unit UnitRecebimentos.Controller;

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
  TRecebimentosController = class
  private
    class function DataSetToRecebimentoJSON(ADataSet: TDataSet): TJSONObject;
  public
    class procedure Router;
    class procedure Get(Req: THorseRequest; Res: THorseResponse);
    class procedure GetForID(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

{ TRecebimentosController }

uses
  UnitConnection.Model.Interfaces,
  UnitDatabase,
  UnitFunctions,
  UnitLegacyHelper,
  UnitRecebimentos.Model,
  UnitConstants;

class function TRecebimentosController.DataSetToRecebimentoJSON(ADataSet: TDataSet): TJSONObject;
var
  LDataPGM: Double;
  LVencimento: Double;
begin
  Result := TJSONObject.Create;
  try
    Result.AddPair('codigo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_CODIGO'))));
    Result.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('REC_VALOR'))));
    
    LVencimento := TLegacyHelper.SafeFieldDateSerial(ADataSet.FindField('REC_VENCIMENTO'));
    Result.AddPair('vencimento', TJSONNumber.Create(LVencimento));
    Result.AddPair('estado', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_ESTADO'))));
    Result.AddPair('duplicata', TLegacyHelper.SafeFieldString(ADataSet.FindField('REC_DUPLICATA')));
    Result.AddPair('fpg', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_FPG'))));
    Result.AddPair('fat', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_FAT'))));
    Result.AddPair('juros', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('REC_JUROS'))));
    Result.AddPair('descontos', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('REC_DESCONTOS'))));
    Result.AddPair('cai', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_CAI'))));
    Result.AddPair('tipo', TLegacyHelper.SafeFieldString(ADataSet.FindField('REC_TIPO')));
    Result.AddPair('con', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_CON'))));
    
    // Data de Pagamento obtida de REC_PGM.RP_DATAPGM ou REC_DATAR (formato Serial Excel / OLE Automation)
    LDataPGM := TLegacyHelper.SafeFieldDateSerial(ADataSet.FindField('RP_DATAPGM'));
    if LDataPGM = 0 then
      LDataPGM := TLegacyHelper.SafeFieldDateSerial(ADataSet.FindField('REC_DATAR'));

    Result.AddPair('datar', TJSONNumber.Create(LDataPGM));
    Result.AddPair('datapgm', TJSONNumber.Create(LDataPGM));
    Result.AddPair('rp_datapgm', TJSONNumber.Create(LDataPGM));
    
    if (ADataSet.FindField('REC_SITUACAO') <> nil) and (not ADataSet.FindField('REC_SITUACAO').IsNull) then
      Result.AddPair('situacao', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_SITUACAO'))))
    else
      Result.AddPair('situacao', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('REC_ESTADO'))));
    Result.AddPair('descontado', 'N');
    Result.AddPair('obs', '');
  except
    Result.Free;
    raise;
  end;
end;

class procedure TRecebimentosController.Get(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  Query: iQuery;
  Filtros: TStringList;
  ParamName, ParamValue, QueryParams: string;
  Limite: Integer;
  Pagina: Integer;
  Pular: Integer;
  SQLBase: string;
  WhereClause: string;
  LResponseJSON: TJSONObject;
  LTotalRegistros: Integer;
  StartDateParam, EndDateParam: string;
begin
  Filtros := TStringList.Create;
  StartDateParam := '';
  EndDateParam := '';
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
          Filtros.Add(Format(
            '(UPPER(r.REC_DUPLICATA) LIKE UPPER(%0:s) OR UPPER(r.REC_TIPO) LIKE UPPER(%0:s))',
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
    end;

    WhereClause := '';
    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
      WhereClause := ' WHERE (r.REC_VENCIMENTO BETWEEN :DATE1 AND :DATE2) ';

    if Filtros.Count > 0 then
    begin
      if WhereClause.IsEmpty then
        WhereClause := ' WHERE (' + String.Join(' AND ', Filtros.ToStringArray) + ') '
      else
        WhereClause := WhereClause + ' AND (' + String.Join(' AND ', Filtros.ToStringArray) + ') ';
    end;

    Query.Clear;
    Query.Add('SELECT COUNT(DISTINCT r.REC_CODIGO) AS TOTAL FROM RECEBIMENTOS r ' + WhereClause);
    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
    begin
      Query.AddParam('DATE1', StartDateParam);
      Query.AddParam('DATE2', EndDateParam);
    end;
    Query.Open;

    if not Query.Dataset.IsEmpty then
      LTotalRegistros := Query.Dataset.Fields[0].AsInteger
    else
      LTotalRegistros := 0;

    if Limite > 0 then
      SQLBase := Format('SELECT FIRST %d SKIP %d ', [Limite, Pular])
    else
      SQLBase := 'SELECT ';

    SQLBase := SQLBase
      + ' r.REC_CODIGO, r.REC_VALOR, r.REC_VENCIMENTO, r.REC_ESTADO, r.REC_DUPLICATA, '
      + ' r.REC_FPG, r.REC_FAT, r.REC_JUROS, r.REC_DESCONTOS, r.REC_CAI, r.REC_TIPO, r.REC_CON, '
      + ' r.REC_DATAR, r.REC_SITUACAO, MAX(p.RP_DATAPGM) AS RP_DATAPGM '
      + ' FROM RECEBIMENTOS r '
      + ' LEFT JOIN REC_PGM p ON p.RP_REC = r.REC_CODIGO '
      + WhereClause
      + ' GROUP BY r.REC_CODIGO, r.REC_VALOR, r.REC_VENCIMENTO, r.REC_ESTADO, r.REC_DUPLICATA, '
      + ' r.REC_FPG, r.REC_FAT, r.REC_JUROS, r.REC_DESCONTOS, r.REC_CAI, r.REC_TIPO, r.REC_CON, '
      + ' r.REC_DATAR, r.REC_SITUACAO '
      + ' ORDER BY r.REC_CODIGO DESC ';

    Query.Clear;
    Query.Add(SQLBase);
    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
    begin
      Query.AddParam('DATE1', StartDateParam);
      Query.AddParam('DATE2', EndDateParam);
    end;
    Query.Open;

    aJson := TJSONArray.Create;
    try
      Query.Dataset.First;
      while not Query.Dataset.Eof do
      begin
        aJson.Add(DataSetToRecebimentoJSON(Query.Dataset));
        Query.Dataset.Next;
      end;

      LResponseJSON := TLegacyHelper.CreatePaginatedResponse(aJson, LTotalRegistros, Pagina, Limite);
      Res.Send<TJSONObject>(LResponseJSON);
    except
      aJson.Free;
      raise;
    end;
  finally
    Filtros.Free;
  end;
end;

class procedure TRecebimentosController.GetForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  LResponseJSON: TJSONObject;
begin
  id := Req.Params.Items['id'].ToInteger();
  Query := TDatabase.Query;
  Query.Add('SELECT r.REC_CODIGO, r.REC_VALOR, r.REC_VENCIMENTO, r.REC_ESTADO, r.REC_DUPLICATA, '
    + ' r.REC_FPG, r.REC_FAT, r.REC_JUROS, r.REC_DESCONTOS, r.REC_CAI, r.REC_TIPO, r.REC_CON, '
    + ' r.REC_DATAR, r.REC_SITUACAO, MAX(p.RP_DATAPGM) AS RP_DATAPGM '
    + ' FROM RECEBIMENTOS r '
    + ' LEFT JOIN REC_PGM p ON p.RP_REC = r.REC_CODIGO '
    + ' WHERE r.REC_CODIGO = :ID '
    + ' GROUP BY r.REC_CODIGO, r.REC_VALOR, r.REC_VENCIMENTO, r.REC_ESTADO, r.REC_DUPLICATA, '
    + ' r.REC_FPG, r.REC_FAT, r.REC_JUROS, r.REC_DESCONTOS, r.REC_CAI, r.REC_TIPO, r.REC_CON, '
    + ' r.REC_DATAR, r.REC_SITUACAO');
  Query.AddParam('ID', id);
  Query.Open;

  if Query.Dataset.IsEmpty then
    Res.Send('').Status(THTTPStatus.NotFound)
  else
  begin
    LResponseJSON := DataSetToRecebimentoJSON(Query.Dataset);
    Res.Send<TJSONObject>(LResponseJSON);
  end;
end;

class procedure TRecebimentosController.Router;
begin
  THorse.Group.Prefix('/v1')
    .Route('/recebimentos').Get(Get)
    .&End
    .Group.Prefix('/v1')
    .Route('/recebimentos/:id').Get(GetForID)
    .&End;
end;

initialization

Swagger.BasePath('v1').Path('recebimentos').Tag('Recebimentos').Get('Lista Todos(as)',
  'Lista todos(as) os(as) Recebimentos').AddResponse(200, 'Operacao bem Sucedida')
  .Schema(TRecebimentos).IsArray(True).&End.AddResponse(400)
  .&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('recebimentos/{id}').Tag('Recebimentos')
  .Get('Obtem um(a) Recebimentos').AddParamPath('id',
  'Id do(a) Recebimentos para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida').Schema(TRecebimentos)
  .&End.AddResponse(404, 'Recebimentos nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End

end.
