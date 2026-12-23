unit UnitProdutos.Controller;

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
  TProdutosController = class
  private
    class function DataSetToProdutoJSON(ADataSet: TDataSet): TJSONObject;
  public
    class procedure Router;
    class procedure Get(Req: THorseRequest; Res: THorseResponse);
    class procedure GetForID(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

{ TProdutosController }

uses
  UnitConnection.Model.Interfaces,
  UnitDatabase,
  UnitFunctions,
  UnitLegacyHelper,
  UnitProdutos.Model,
  UnitConstants;

class function TProdutosController.DataSetToProdutoJSON(ADataSet: TDataSet): TJSONObject;
var
  LNome: string;
  LQuant, LQuantMin: Double;
begin
  Result := TJSONObject.Create;
  try
    LNome := TLegacyHelper.SafeFieldString(ADataSet.FindField('EST_NOME'));
    if LNome.IsEmpty then
      LNome := TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_NOME'));
    if LNome.IsEmpty then
      LNome := TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_DESCRICAO'), 'Item sem Nome');

    LQuant := TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_QUANTIDADE'));
    LQuantMin := TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_QUANTIDADEM'));

    Result.AddPair('codigo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_CODIGO'))));
    Result.AddPair('est', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_EST'))));
    Result.AddPair('codfor', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_FOR'))));
    Result.AddPair('fabricante', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_FABRICANTE')));
    Result.AddPair('quantidadem', TJSONNumber.Create(LQuantMin));
    Result.AddPair('quant_min', TJSONNumber.Create(LQuantMin));
    Result.AddPair('estoque_minimo', TJSONNumber.Create(LQuantMin));
    Result.AddPair('quantidade', TJSONNumber.Create(LQuant));
    Result.AddPair('estoque', TJSONNumber.Create(LQuant));
    Result.AddPair('valorv', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORV'))));
    Result.AddPair('valorcm', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORCM'))));
    Result.AddPair('valorc', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORC'))));
    Result.AddPair('valorl', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORL'))));
    Result.AddPair('valorf', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORF'))));
    Result.AddPair('quantidadef', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_QUANTIDADEF'))));
    Result.AddPair('local', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_LOCAL')));
    Result.AddPair('embalagem', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_EMBALAGEM')));
    
    TLegacyHelper.AddSafeDate(Result, 'datauc', ADataSet.FindField('PRO_DATAUC'));
    Result.AddPair('gru', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_GRU'))));
    Result.AddPair('descricao', LNome);
    
    TLegacyHelper.AddSafeDate(Result, 'dataua', ADataSet.FindField('PRO_DATAUA'));
    Result.AddPair('abc', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_ABC')));
    Result.AddPair('codbarra', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_CODBARRA')));
    Result.AddPair('valors', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORS'))));
    Result.AddPair('tipo', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_TIPO'))));
    Result.AddPair('totalizador', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_TOTALIZADOR'))));
    Result.AddPair('nome', LNome);
    Result.AddPair('produto_nome', LNome);
    Result.AddPair('desc', LNome);
    Result.AddPair('estado', UpperCase(Trim(TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_ESTADO'), 'ATIVO'))));
    Result.AddPair('gtin', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_GTIN'), TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_CODBARRA'))));
    Result.AddPair('iat', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_IAT')));
    Result.AddPair('ippt', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_IPPT')));
    Result.AddPair('aliqicms_opint', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_ALIQICMS_OPINT'))));
    Result.AddPair('perc_red_opint', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_PERC_RED_OPINT'))));
    Result.AddPair('um', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_EMBALAGEM'), 'UN'));
    Result.AddPair('genero', TJSONNumber.Create(0));
    Result.AddPair('ncm', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_NCM')));
    Result.AddPair('cfop', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_CFOP')));
    Result.AddPair('excecao_ncm', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(ADataSet.FindField('PRO_EXCECAO_NCM'))));
    Result.AddPair('tipo_item', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_TIPO_ITEM')));
    Result.AddPair('balanca', '');
    Result.AddPair('dias_validade', TJSONNumber.Create(0));
    Result.AddPair('valorv_prazo', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(ADataSet.FindField('PRO_VALORV_PRAZO'))));
    Result.AddPair('lote', '');
    Result.AddPair('cest', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_CEST')));
    Result.AddPair('fcp', TLegacyHelper.SafeFieldString(ADataSet.FindField('PRO_FCP')));
    Result.AddPair('texto_semente_tratada', '');
  except
    Result.Free;
    raise;
  end;
end;

class procedure TProdutosController.Get(Req: THorseRequest; Res: THorseResponse);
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
  LStockStatus: string;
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

    // Trata stockStatus
    LStockStatus := '';
    if Req.Query.ContainsKey('stockStatus') then
      LStockStatus := Req.Query.Items['stockStatus'].ToUpper;

    if (LStockStatus = 'SEM_ESTOQUE') or (LStockStatus = 'ZERO_STOCK') or (LStockStatus = 'SEM-ESTOQUE') then
      Filtros.Add('(UPPER(TRIM(COALESCE(p.PRO_ESTADO, ''ATIVO''))) IN (''ATIVO'', ''A'', '''') AND COALESCE(p.PRO_QUANTIDADE, 0) <= 0)')
    else if (LStockStatus = 'ACABANDO') or (LStockStatus = 'QUASE_ACABANDO') or (LStockStatus = 'QUASE-ACABANDO') or (LStockStatus = 'BAIXO') or (LStockStatus = 'LOW_STOCK') then
      Filtros.Add('(UPPER(TRIM(COALESCE(p.PRO_ESTADO, ''ATIVO''))) IN (''ATIVO'', ''A'', '''') '
        + 'AND COALESCE(p.PRO_QUANTIDADE, 0) > 0 '
        + 'AND (COALESCE(p.PRO_QUANTIDADE, 0) <= COALESCE(p.PRO_QUANTIDADEM, 0) '
        + 'OR (COALESCE(p.PRO_QUANTIDADEM, 0) <= 0 AND COALESCE(p.PRO_QUANTIDADE, 0) <= 3)))')
    else if (LStockStatus = 'INACTIVE') or (LStockStatus = 'INATIVO') or (LStockStatus = 'INATIVOS') then
      Filtros.Add('(UPPER(TRIM(COALESCE(p.PRO_ESTADO, ''ATIVO''))) NOT IN (''ATIVO'', ''A'', ''''))')
    else if (LStockStatus = 'ALL') or (LStockStatus = 'TODOS') then
    begin
      // Nao filtra situacao nem estoque
    end
    else
      // Padrao: apenas ativos
      Filtros.Add('(UPPER(TRIM(COALESCE(p.PRO_ESTADO, ''ATIVO''))) IN (''ATIVO'', ''A'', ''''))');

    // Filtros adicionais
    for QueryParams in Req.Query.Dictionary.Keys do
    begin
      ParamName := QueryParams.ToUpper;
      ParamValue := Req.Query.Items[QueryParams].Replace('''', '');

      if (ParamName = 'LIMIT') or (ParamName = 'PAGE') or (ParamName = 'STOCKSTATUS') then
        Continue;

      if ParamName = 'SEARCH' then
      begin
        if not ParamValue.IsEmpty then
        begin
          Filtros.Add(Format(
            '((UPPER(e.EST_NOME) LIKE UPPER(%0:s)) OR (UPPER(p.PRO_NOME) LIKE UPPER(%0:s)) OR (UPPER(p.PRO_DESCRICAO) LIKE UPPER(%0:s)) OR (UPPER(p.PRO_FABRICANTE) LIKE UPPER(%0:s)) OR (CAST(p.PRO_CODIGO AS VARCHAR(15)) LIKE %0:s))',
            [QuotedStr('%' + ParamValue + '%')]));
        end;
        Continue;
      end;

      if not ParamValue.IsEmpty then
        Filtros.Add(Format('(UPPER(p.%s) LIKE UPPER(%s))', [ParamName, QuotedStr('%' + ParamValue + '%')]));
    end;

    WhereClause := '';
    if Filtros.Count > 0 then
      WhereClause := 'WHERE ' + String.Join(' AND ', Filtros.ToStringArray);

    Query.Clear;
    Query.Open('SELECT COUNT(p.PRO_CODIGO) AS TOTAL FROM PRODUTOS p '
      + ' LEFT JOIN ESTOQUE e ON (e.EST_CODIGO = p.PRO_EST OR e.EST_CODIGO = p.PRO_CODIGO) '
      + WhereClause);

    if not Query.Dataset.IsEmpty then
      LTotalRegistros := Query.Dataset.Fields[0].AsInteger
    else
      LTotalRegistros := 0;

    if Limite > 0 then
      SQLBase := Format('SELECT FIRST %d SKIP %d p.*, e.EST_NOME FROM PRODUTOS p LEFT JOIN ESTOQUE e ON (e.EST_CODIGO = p.PRO_EST OR e.EST_CODIGO = p.PRO_CODIGO) ', [Limite, Pular])
    else
      SQLBase := 'SELECT p.*, e.EST_NOME FROM PRODUTOS p LEFT JOIN ESTOQUE e ON (e.EST_CODIGO = p.PRO_EST OR e.EST_CODIGO = p.PRO_CODIGO) ';

    Query.Clear;
    Query.Add(SQLBase);
    if not WhereClause.IsEmpty then
      Query.Add(WhereClause);
    Query.Add('ORDER BY p.PRO_CODIGO');
    Query.Open;

    aJson := TJSONArray.Create;
    try
      Query.Dataset.First;
      while not Query.Dataset.Eof do
      begin
        aJson.Add(DataSetToProdutoJSON(Query.Dataset));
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

class procedure TProdutosController.GetForID(Req: THorseRequest; Res: THorseResponse);
var
  id: Integer;
  Query: iQuery;
  LResponseJSON: TJSONObject;
begin
  id := Req.Params.Items['id'].ToInteger();
  Query := TDatabase.Query;
  Query.Add('SELECT p.*, e.EST_NOME FROM PRODUTOS p '
    + ' LEFT JOIN ESTOQUE e ON (e.EST_CODIGO = p.PRO_EST OR e.EST_CODIGO = p.PRO_CODIGO) '
    + ' WHERE p.PRO_CODIGO = :ID');
  Query.AddParam('ID', id);
  Query.Open;

  if Query.Dataset.IsEmpty then
    Res.Send('').Status(THTTPStatus.NotFound)
  else
  begin
    LResponseJSON := DataSetToProdutoJSON(Query.Dataset);
    Res.Send<TJSONObject>(LResponseJSON);
  end;
end;

class procedure TProdutosController.Router;
begin
  THorse.Group.Prefix('/v1')
    .Route('/produtos').Get(Get)
    .&End
    .Group.Prefix('/v1')
    .Route('/produtos/:id').Get(GetForID)
    .&End;
end;

initialization

Swagger.BasePath('v1').Path('produtos').Tag('Produtos').Get('Lista Todos(as)',
  'Lista todos(as) os(as) Produtos').AddResponse(200, 'Operacao bem Sucedida')
  .Schema(TProdutos).IsArray(True).&End.AddResponse(400)
  .&End.AddResponse(500).&End.&End
  .&End.&End.BasePath('v1').Path('produtos/{id}').Tag('Produtos')
  .Get('Obtem um(a) Produtos').AddParamPath('id',
  'Id do(a) Produtos para buscar').Required(True).Schema(SWAG_INTEGER)
  .&End.AddResponse(200, 'Operacao bem Sucedida').Schema(TProdutos)
  .&End.AddResponse(404, 'Produtos nao encontrado(a)').&End.AddResponse(400,
  'BadRequest').Schema(TAPIError).&End.AddResponse(500).&End.&End
  .&End.&End

end.
