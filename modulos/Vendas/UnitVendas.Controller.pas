unit UnitVendas.Controller;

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
  TVendasController = class
  private
    class function DataSetToVendaJSON(ADataSet: TDataSet; AIncludeItens: Boolean = True): TJSONObject;
    class function ObterItensVendaJSON(AVendaCodigo: Integer): TJSONArray;
  public
    class procedure Router;
    class procedure Get(Req: THorseRequest; Res: THorseResponse);
    class procedure GetForID(Req: THorseRequest; Res: THorseResponse);
    class procedure GetVendaResumoForID(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

{ TVendasController }

uses
  UnitConnection.Model.Interfaces,
  UnitDatabase,
  UnitFunctions,
  UnitLegacyHelper,
  UnitVendas.Model,
  UnitConstants;

class function TVendasController.ObterItensVendaJSON(AVendaCodigo: Integer): TJSONArray;
var
  QueryItens: iQuery;
  LItemJSON: TJSONObject;
  LNome: string;
begin
  Result := TJSONArray.Create;
  try
    QueryItens := TDatabase.Query;
    QueryItens.Add('SELECT ve.VE_CODIGO, ve.VE_VEN, ve.VE_PRO, ve.VE_QUANTIDADE, ve.VE_VALOR, '
      + ' ve.VE_VALORB, ve.VE_LUCRO, ve.VE_ESTADO, '
      + ' COALESCE(NULLIF(TRIM(ve.VE_NOME), ''''), e.EST_NOME, p.PRO_NOME, p.PRO_DESCRICAO) AS PRODUTO_NOME '
      + ' FROM VEN_EST ve '
      + ' LEFT JOIN PRODUTOS p ON p.PRO_CODIGO = ve.VE_PRO '
      + ' LEFT JOIN ESTOQUE e ON (e.EST_CODIGO = p.PRO_EST OR e.EST_CODIGO = ve.VE_PRO) '
      + ' WHERE ve.VE_VEN = :VENDA '
      + ' ORDER BY ve.VE_CODIGO');
    QueryItens.AddParam('VENDA', AVendaCodigo);
    QueryItens.Open;

    while not QueryItens.Dataset.Eof do
    begin
      LItemJSON := TJSONObject.Create;
      try
        LNome := TLegacyHelper.SafeFieldString(QueryItens.Dataset.FindField('PRODUTO_NOME'), 'Item sem Nome');
        LItemJSON.AddPair('codigo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(QueryItens.Dataset.FindField('VE_CODIGO'))));
        LItemJSON.AddPair('ven', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(QueryItens.Dataset.FindField('VE_VEN'))));
        LItemJSON.AddPair('pro', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(QueryItens.Dataset.FindField('VE_PRO'))));
        
        // Chaves esperadas pelo SalesDetailsModal.jsx (nome, descricao, desc)
        LItemJSON.AddPair('nome', LNome);
        LItemJSON.AddPair('descricao', LNome);
        LItemJSON.AddPair('desc', LNome);
        LItemJSON.AddPair('produto_nome', LNome);
        LItemJSON.AddPair('ve_nome', LNome);
        
        LItemJSON.AddPair('quantidade', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(QueryItens.Dataset.FindField('VE_QUANTIDADE'))));
        LItemJSON.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(QueryItens.Dataset.FindField('VE_VALOR'))));
        LItemJSON.AddPair('valorp', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(QueryItens.Dataset.FindField('VE_VALORB'), TLegacyHelper.SafeFieldFloat(QueryItens.Dataset.FindField('VE_VALOR')))));
        LItemJSON.AddPair('lucro', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(QueryItens.Dataset.FindField('VE_LUCRO'))));
        LItemJSON.AddPair('comissao', TJSONNumber.Create(0.0));
        LItemJSON.AddPair('estado', TLegacyHelper.SafeFieldString(QueryItens.Dataset.FindField('VE_ESTADO'), 'I'));

        Result.Add(LItemJSON);
      except
        LItemJSON.Free;
        raise;
      end;
      QueryItens.Dataset.Next;
    end;
  except
    Result.Free;
    raise;
  end;
end;

class function TVendasController.DataSetToVendaJSON(ADataSet: TDataSet; AIncludeItens: Boolean = True): TJSONObject;
var
  LVendaCodigo: Integer;
  LFunObj, LCliObj: TJSONObject;
  LItensArray: TJSONArray;
  LFunCodigo, LCliCodigo: Integer;
begin
  Result := TJSONObject.Create;
  try
    LVendaCodigo := TLegacyHelper.SafeFieldInteger(ADataSet.FindField('VEN_CODIGO'));
    Result.AddPair('codigo', TJSONNumber.Create(LVendaCodigo));
    
    // Data e Hora em formato Serial Excel / OLE Automation Date (esperado pelo formatExcelDate e formatExcelTime)
    Result.AddPair('data', TJSONNumber.Create(TLegacyHelper.SafeFieldDateSerial(ADataSet.FindField('VEN_DATA'))));
    Result.AddPair('hora', TJSONNumber.Create(TLegacyHelper.SafeFieldTimeSerial(ADataSet.FindField('VEN_HORA'))));
    Result.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('VEN_VALOR'))));
    Result.AddPair('datac', TJSONNumber.Create(TLegacyHelper.SafeFieldDateSerial(ADataSet.FindField('VEN_DATAC'))));
    Result.AddPair('nf', TLegacyHelper.SafeFieldString(ADataSet.FindField('VEN_NF')));
    Result.AddPair('estado', '');
    Result.AddPair('serie', '');
    Result.AddPair('diferenca', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('VEN_DIFERENCA'))));
    Result.AddPair('juros_aplicados', TJSONNumber.Create(0.0));
    Result.AddPair('devolucao_p', '');
    Result.AddPair('pdv', TJSONNumber.Create(0));
    Result.AddPair('fat', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('FAT_CODIGO'))));
    Result.AddPair('dav', TJSONNumber.Create(0));

    // Vendedor / Funcionário
    LFunCodigo := TLegacyHelper.SafeFieldInteger(ADataSet.FindField('VEN_VENDEDOR'));
    if LFunCodigo = 0 then
      LFunCodigo := TLegacyHelper.SafeFieldInteger(ADataSet.FindField('VEN_FUN'));
    if LFunCodigo = 0 then
      LFunCodigo := TLegacyHelper.SafeFieldInteger(ADataSet.FindField('FUN_CODIGO'));

    Result.AddPair('codfun', TJSONNumber.Create(LFunCodigo));
    Result.AddPair('vendedor', TJSONNumber.Create(LFunCodigo));
    Result.AddPair('funcionario_nome', TLegacyHelper.SafeFieldString(ADataSet.FindField('FUN_NOME')));

    if LFunCodigo > 0 then
    begin
      LFunObj := TJSONObject.Create;
      LFunObj.AddPair('codigo', TJSONNumber.Create(LFunCodigo));
      LFunObj.AddPair('nome', TLegacyHelper.SafeFieldString(ADataSet.FindField('FUN_NOME')));
      LFunObj.AddPair('cpf', '');
      LFunObj.AddPair('email', '');
      LFunObj.AddPair('rg', '');
      LFunObj.AddPair('celular', '');
      Result.AddPair('fun', LFunObj);
    end
    else
      Result.AddPair('fun', TJSONNull.Create);

    // Cliente
    LCliCodigo := TLegacyHelper.SafeFieldInteger(ADataSet.FindField('CLI_CODIGO'));
    if LCliCodigo = 0 then
      LCliCodigo := TLegacyHelper.SafeFieldInteger(ADataSet.FindField('FAT_CLI'));

    Result.AddPair('codcli', TJSONNumber.Create(LCliCodigo));
    Result.AddPair('cliente_nome', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_NOME')));

    if LCliCodigo > 0 then
    begin
      LCliObj := TJSONObject.Create;
      LCliObj.AddPair('codigo', TJSONNumber.Create(LCliCodigo));
      LCliObj.AddPair('nome', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_NOME')));
      LCliObj.AddPair('fone', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_FONE')));
      LCliObj.AddPair('email', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_EMAIL')));
      LCliObj.AddPair('celular', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CELULAR')));
      LCliObj.AddPair('cnpj_cpf', TLegacyHelper.SafeFieldString(ADataSet.FindField('CLI_CNPJ_CPF')));
      Result.AddPair('cli', LCliObj);
    end
    else
      Result.AddPair('cli', TJSONNull.Create);

    // Itens
    if AIncludeItens then
      LItensArray := ObterItensVendaJSON(LVendaCodigo)
    else
      LItensArray := TJSONArray.Create;

    Result.AddPair('itens', LItensArray);
    Result.AddPair('lista_filhos', TJSONArray(LItensArray.Clone));
  except
    Result.Free;
    raise;
  end;
end;

class procedure TVendasController.Get(Req: THorseRequest; Res: THorseResponse);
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
            '(CAST(v.VEN_CODIGO AS VARCHAR(15)) LIKE %0:s OR UPPER(fu.FUN_NOME) LIKE UPPER(%0:s) OR UPPER(c.CLI_NOME) LIKE UPPER(%0:s))',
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

    // Filtro padrao: vendas ativas (VEN_DATAC nula ou 01/01/1900)
    WhereClause := ' WHERE (v.VEN_DATAC IS NULL OR v.VEN_DATAC = ''01/01/1900'' OR v.VEN_DATAC = ''1900-01-01'') ';

    if not StartDateParam.IsEmpty and not EndDateParam.IsEmpty then
      WhereClause := WhereClause + ' AND (v.VEN_DATA BETWEEN :DATE1 AND :DATE2) ';

    if Filtros.Count > 0 then
      WhereClause := WhereClause + ' AND (' + String.Join(' AND ', Filtros.ToStringArray) + ') ';

    // Contagem de registros
    Query.Clear;
    Query.Add('SELECT COUNT(DISTINCT v.VEN_CODIGO) AS TOTAL FROM VENDAS v '
      + ' LEFT JOIN FUNCIONARIOS fu ON fu.FUN_CODIGO = COALESCE(NULLIF(v.VEN_VENDEDOR, 0), v.VEN_FUN) '
      + ' LEFT JOIN FATURAMENTOS f ON f.FAT_DESCRICAO = v.VEN_CODIGO AND f.FAT_TIPO = 1 '
      + ' LEFT JOIN CLIENTES c ON c.CLI_CODIGO = f.FAT_CLI '
      + WhereClause);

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
      + ' v.VEN_CODIGO, v.VEN_DATA, v.VEN_HORA, v.VEN_VALOR, v.VEN_DATAC, v.VEN_NF, v.VEN_DIFERENCA, v.VEN_FUN, v.VEN_VENDEDOR, '
      + ' fu.FUN_CODIGO, fu.FUN_NOME, '
      + ' f.FAT_CODIGO, f.FAT_CLI, '
      + ' c.CLI_CODIGO, c.CLI_NOME, c.CLI_FONE, c.CLI_EMAIL, c.CLI_CELULAR, c.CLI_CNPJ_CPF '
      + ' FROM VENDAS v '
      + ' LEFT JOIN FUNCIONARIOS fu ON fu.FUN_CODIGO = COALESCE(NULLIF(v.VEN_VENDEDOR, 0), v.VEN_FUN) '
      + ' LEFT JOIN FATURAMENTOS f ON f.FAT_DESCRICAO = v.VEN_CODIGO AND f.FAT_TIPO = 1 '
      + ' LEFT JOIN CLIENTES c ON c.CLI_CODIGO = f.FAT_CLI '
      + WhereClause
      + ' ORDER BY v.VEN_CODIGO DESC ';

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
        aJson.Add(DataSetToVendaJSON(Query.Dataset, True));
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

class procedure TVendasController.GetForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  LResponseJSON: TJSONObject;
begin
  id := Req.Params.Items['id'].ToInteger();
  Query := TDatabase.Query;
  Query.Add('SELECT v.VEN_CODIGO, v.VEN_DATA, v.VEN_HORA, v.VEN_VALOR, v.VEN_DATAC, v.VEN_NF, v.VEN_DIFERENCA, v.VEN_FUN, v.VEN_VENDEDOR, '
    + ' fu.FUN_CODIGO, fu.FUN_NOME, '
    + ' f.FAT_CODIGO, f.FAT_CLI, '
    + ' c.CLI_CODIGO, c.CLI_NOME, c.CLI_FONE, c.CLI_EMAIL, c.CLI_CELULAR, c.CLI_CNPJ_CPF '
    + ' FROM VENDAS v '
    + ' LEFT JOIN FUNCIONARIOS fu ON fu.FUN_CODIGO = COALESCE(NULLIF(v.VEN_VENDEDOR, 0), v.VEN_FUN) '
    + ' LEFT JOIN FATURAMENTOS f ON f.FAT_DESCRICAO = v.VEN_CODIGO AND f.FAT_TIPO = 1 '
    + ' LEFT JOIN CLIENTES c ON c.CLI_CODIGO = f.FAT_CLI '
    + ' WHERE v.VEN_CODIGO = :ID');
  Query.AddParam('ID', id);
  Query.Open;

  if Query.Dataset.IsEmpty then
    Res.Send('').Status(THTTPStatus.NotFound)
  else
  begin
    LResponseJSON := DataSetToVendaJSON(Query.Dataset, True);
    Res.Send<TJSONObject>(LResponseJSON);
  end;
end;

class procedure TVendasController.GetVendaResumoForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  aJson: TJSONArray;
  LItemJSON: TJSONObject;
begin
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    id := Req.Params.Items['id'].ToInteger();
    
    // Consulta parcelas e faturamento associados a venda via FATURAMENTOS e RECEBIMENTOS
    Query.Add('SELECT f.FAT_DATA AS data_pf, r.REC_DUPLICATA AS duplicata, r.REC_VENCIMENTO AS vencimento, '
      + ' COALESCE(NULLIF(TRIM(tp.TP_DESCRICAO), ''''), NULLIF(TRIM(r.REC_TIPO), ''''), ''CARTEIRA'') AS tipo_pgm, '
      + ' (COALESCE(r.REC_VALOR, 0) + COALESCE(r.REC_JUROS, 0) - COALESCE(r.REC_DESCONTOS, 0)) AS valor '
      + ' FROM FATURAMENTOS f '
      + ' JOIN RECEBIMENTOS r ON r.REC_FAT = f.FAT_CODIGO '
      + ' LEFT JOIN TIPO_PGM tp ON tp.TP_CODIGO = r.REC_CON '
      + ' WHERE f.FAT_DESCRICAO = :VENDA AND f.FAT_TIPO = 1 '
      + ' AND COALESCE(r.REC_SITUACAO, 0) < 3 '
      + ' ORDER BY r.REC_VENCIMENTO');
    Query.AddParam('VENDA', id);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItemJSON := TJSONObject.Create;
      try
        TLegacyHelper.AddSafeDate(LItemJSON, 'data_pf', Query.Dataset.FindField('data_pf'));
        LItemJSON.AddPair('duplicata', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('duplicata')));
        TLegacyHelper.AddSafeDate(LItemJSON, 'vencimento', Query.Dataset.FindField('vencimento'));
        LItemJSON.AddPair('tipo_pgm', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('tipo_pgm'), 'CARTEIRA'));
        LItemJSON.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('valor'))));
        aJson.Add(LItemJSON);
      except
        LItemJSON.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    Res.Send<TJSONArray>(aJson);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TVendasController.Router;
begin
  THorse.Group.Prefix('/v1')
    .Route('/vendas').Get(Get)
    .&End
    .Group.Prefix('/v1')
    .Route('/vendas/:id').Get(GetForID)
    .&End
    .Group.Prefix('/v1')
    .Route('/vendas/:id/resumo').Get(GetVendaResumoForID)
    .&End;
end;

initialization

Swagger.BasePath('v1').Path('vendas').Tag('Vendas').Get('Lista Todos(as)',
  'Lista todos(as) os(as) Vendas').AddResponse(200, 'Operacao bem Sucedida')
  .Schema(TVendas).IsArray(True).&End.AddResponse(400)
  .&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('vendas/{id}').Tag('Vendas')
  .Get('Obtem um(a) Vendas').AddParamPath('id',
  'Id do(a) Vendas para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida').Schema(TVendas)
  .&End.AddResponse(404, 'Vendas nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('vendas/{id}/resumo').Tag('Vendas')
  .Get('Obtem parcelas de uma Venda').AddParamPath('id',
  'Id do(a) Vendas para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida')
  .&End.AddResponse(404, 'Vendas nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End

end.
