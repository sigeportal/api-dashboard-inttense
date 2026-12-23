unit UnitClientes.Controller;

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
  TClientesController = class
  private
    class function DataSetToClienteJSON(ADataSet: TDataSet): TJSONObject;
  public
    class procedure Router;
    class procedure Get(Req: THorseRequest; Res: THorseResponse);
    class procedure GetForID(Req: THorseRequest; Res: THorseResponse);
    class procedure GetValorDevedorForID(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

{ TClientesController }

uses
  UnitConnection.Model.Interfaces,
  UnitDatabase,
  UnitFunctions,
  UnitLegacyHelper,
  UnitClientes.Model,
  UnitConstants;

class function TClientesController.DataSetToClienteJSON(ADataSet: TDataSet): TJSONObject;
begin
  Result := TJSONObject.Create;
  try
    Result.AddPair('codigo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_CODIGO'))));
    Result.AddPair('nome', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_NOME')));
    Result.AddPair('endereco', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_ENDERECO')));
    Result.AddPair('bairro', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_BAIRRO')));
    Result.AddPair('cidade', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CIDADE')));
    Result.AddPair('cep', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CEP')));
    Result.AddPair('uf', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_UF')));
    Result.AddPair('fone', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_FONE')));
    Result.AddPair('email', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_EMAIL')));
    
    TLegacyHelper.AddSafeDate(Result, 'datac', ADataSet.FindField('CLI_DATAC'));
    TLegacyHelper.AddSafeDate(Result, 'datau', ADataSet.FindField('CLI_DATAU'));
    
    Result.AddPair('tipo', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_TIPO')));
    Result.AddPair('celular', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CELULAR')));
    Result.AddPair('endcorresp', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_ENDCORRESP')));
    Result.AddPair('obs', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_OBS')));
    Result.AddPair('cnpj_cpf', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CNPJ_CPF')));
    Result.AddPair('situacao', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_SITUACAO')));
    Result.AddPair('plano', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_PLANO'))));
    Result.AddPair('limite', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('CLI_LIMITE'))));
    
    TLegacyHelper.AddSafeDate(Result, 'datanasc', ADataSet.FindField('CLI_DATANASC'));
    
    Result.AddPair('rg', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_RG')));
    Result.AddPair('pai', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_PAI')));
    Result.AddPair('mae', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_MAE')));
    Result.AddPair('fidelidade', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_FIDELIDADE')));
    Result.AddPair('desconto', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('CLI_DESCONTO'))));
    Result.AddPair('conjuge', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CONJUGE')));
    Result.AddPair('inadimplencia', TJSONNumber.Create(0));
    Result.AddPair('insc_estadual', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_INSC_ESTADUAL')));
    Result.AddPair('insc_municipal', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_INSC_MUNICIPAL')));
    Result.AddPair('cod_pais', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_COD_PAIS'))));
    Result.AddPair('cod_munic', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_COD_MUNIC'))));
    Result.AddPair('suframa', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_SUFRAMA')));
    Result.AddPair('numero', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_NUMERO')));
    Result.AddPair('complemento', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_COMPLEMENTO')));
    Result.AddPair('classificacao', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('CLI_CLASSIFICACAO'))));
    Result.AddPair('nota', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_NOTA')));
    Result.AddPair('classificacao2', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('CLI_CLASSIFICACAO2'))));
    Result.AddPair('descontar', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_DESCONTAR')));
    Result.AddPair('cadastro', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CADASTRO')));
    
    TLegacyHelper.AddSafeDate(Result, 'data_u_a', ADataSet.FindField('CLI_DATA_U_A'));
    
    Result.AddPair('bairroc', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_BAIRROC')));
    Result.AddPair('cidadec', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CIDADEC')));
    Result.AddPair('limite_tit', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('CLI_LIMITE_TIT'))));
    Result.AddPair('tipo_entr', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_TIPO_ENTR'))));
    
    TLegacyHelper.AddSafeDate(Result, 'vencimento', ADataSet.FindField('CLI_VENCIMENTO'));
    
    Result.AddPair('indic_ie', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_INDIC_IE')));
    Result.AddPair('cid', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_CID'))));
    Result.AddPair('pmr', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_PMR'))));
    Result.AddPair('razao_social', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_RAZAO_SOCIAL')));
    Result.AddPair('senha', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_SENHA')));
    Result.AddPair('caminho_foto', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CAMINHO_FOTO')));
    
    TLegacyHelper.AddSafeDate(Result, 'validade_cartao', ADataSet.FindField('CLI_VALIDADE_CARTAO'));
    
    Result.AddPair('estado', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_UF')));
  except
    Result.Free;
    raise;
  end;
end;

class procedure TClientesController.Get(Req: THorseRequest; Res: THorseResponse);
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
begin
  Filtros := TStringList.Create;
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

    // Filtros dinamicos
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
            '((UPPER(CLI_NOME) LIKE UPPER(%0:s)) OR (CLI_CELULAR LIKE %0:s) OR (UPPER(CLI_EMAIL) LIKE UPPER(%0:s)) OR (UPPER(CLI_CIDADE) LIKE UPPER(%0:s)) OR (UPPER(CLI_UF) LIKE UPPER(%0:s)) OR (CLI_CNPJ_CPF LIKE %0:s))',
            [QuotedStr('%' + ParamValue + '%')]));
        end;
        Continue;
      end;

      if not ParamValue.IsEmpty then
        Filtros.Add(Format('(UPPER(%s) LIKE UPPER(%s))', [ParamName, QuotedStr('%' + ParamValue + '%')]));
    end;

    WhereClause := '';
    if Filtros.Count > 0 then
      WhereClause := 'WHERE ' + String.Join(' AND ', Filtros.ToStringArray);

    Query.Clear;
    Query.Open('SELECT COUNT(CLI_CODIGO) AS TOTAL FROM CLIENTES ' + WhereClause);

    if not Query.Dataset.IsEmpty then
      LTotalRegistros := Query.Dataset.Fields[0].AsInteger
    else
      LTotalRegistros := 0;

    if Limite > 0 then
      SQLBase := Format('SELECT FIRST %d SKIP %d cl.* FROM CLIENTES cl', [Limite, Pular])
    else
      SQLBase := 'SELECT cl.* FROM CLIENTES cl';

    Query.Clear;
    Query.Add(SQLBase);
    if not WhereClause.IsEmpty then
      Query.Add(WhereClause);
    Query.Add('ORDER BY cl.CLI_CODIGO');
    Query.Open;

    aJson := TJSONArray.Create;
    try
      Query.Dataset.First;
      while not Query.Dataset.Eof do
      begin
        aJson.Add(DataSetToClienteJSON(Query.Dataset));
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

class procedure TClientesController.GetForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  LResponseJSON: TJSONObject;
begin
  id := Req.Params.Items['id'].ToInteger();
  Query := TDatabase.Query;
  Query.Add('SELECT cl.* FROM CLIENTES cl WHERE cl.CLI_CODIGO = :ID');
  Query.AddParam('ID', id);
  Query.Open;

  if Query.Dataset.IsEmpty then
    Res.Send('').Status(THTTPStatus.NotFound)
  else
  begin
    LResponseJSON := DataSetToClienteJSON(Query.Dataset);
    Res.Send<TJSONObject>(LResponseJSON);
  end;
end;

class procedure TClientesController.GetValorDevedorForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  LItemJSON: TJSONObject;
  LValor: Double;
begin
  Query := TDatabase.Query;
  id := Req.Params.Items['id'].ToInteger();

  // Verifica se o cliente existe
  Query.Add('SELECT CLI_CODIGO FROM CLIENTES WHERE CLI_CODIGO = :CLIENTE');
  Query.AddParam('CLIENTE', id);
  Query.Open();
  if Query.Dataset.IsEmpty then
  begin
    Res.Send('').Status(THTTPStatus.NotFound);
    Exit;
  end;

  // Obtem o valor devedor (rec_estado < 3 sao titulos em aberto)
  Query.Clear;
  Query.Add('SELECT COALESCE(SUM(COALESCE(r.REC_VALOR, 0) + COALESCE(r.REC_JUROS, 0) - COALESCE(r.REC_DESCONTOS, 0)), 0) AS VALOR'
      + ' FROM FATURAMENTOS f'
      + ' JOIN RECEBIMENTOS r ON f.FAT_CODIGO = r.REC_FAT AND r.REC_ESTADO < 3'
      + ' WHERE f.FAT_CLI = :CLIENTE');
  Query.AddParam('CLIENTE', id);
  Query.Open();

  if not Query.Dataset.FieldByName('VALOR').IsNull then
    LValor := Query.Dataset.FieldByName('VALOR').AsFloat
  else
    LValor := 0.0;

  LItemJSON := TJSONObject.Create;
  LItemJSON.AddPair('vlr_devedor', TJSONNumber.Create(LValor));
  Res.Send<TJSONObject>(LItemJSON);
end;

class procedure TClientesController.Router;
begin
  THorse.Group.Prefix('/v1')
    .Route('/clientes').Get(Get)
    .&End
    .Group.Prefix('/v1')
    .Route('/clientes/:id').Get(GetForID)
    .&End
    .Group.Prefix('/v1')
    .Route('/clientes/:id/valor-devedor').Get(GetValorDevedorForID)
    .&End;
end;

initialization

Swagger.BasePath('v1').Path('clientes').Tag('Clientes').Get('Lista Todos(as)',
  'Lista todos(as) os(as) Clientes').AddResponse(200, 'Operacao bem Sucedida')
  .Schema(TClientes).IsArray(True).&End.AddResponse(400)
  .&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('clientes/{id}').Tag('Clientes')
  .Get('Obtem um(a) Clientes').AddParamPath('id',
  'Id do(a) Clientes para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida').Schema(TClientes)
  .&End.AddResponse(404, 'Clientes nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('clientes/{id}/valor-devedor').Tag('Clientes')
  .Get('Obtem valor devedor de um cliente').AddParamPath('id',
  'Id do(a) Clientes para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida')
  .&End.AddResponse(404, 'Clientes nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End

end.
