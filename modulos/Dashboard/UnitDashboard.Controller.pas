unit UnitDashboard.Controller;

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
  TDashboardClientesCidade = class
  private
    Fcidade: string;
    Fclientes: Integer;
  public
    property cidade: string read Fcidade write Fcidade;
    property clientes: Integer read Fclientes write Fclientes;
  end;

  TDashboardProdutosEstoque = class
  private
    Fnome: string;
    Ffabricante: string;
    Fquantidade: Double;
    Fvalorv: Double;
  public
    property nome: string read Fnome write Fnome;
    property fabricante: string read Ffabricante write Ffabricante;
    property quantidade: Double read Fquantidade write Fquantidade;
    property valorv: Double read Fvalorv write Fvalorv;
  end;

  TDashboardMovimentacoes = class
  private
    Fdata: string;
    Fcredito: Double;
    Fdebito: Double;
  public
    property data: string read Fdata write Fdata;
    property credito: Double read Fcredito write Fcredito;
    property debito: Double read Fdebito write Fdebito;
  end;

  TDashboardVendasData = class
  private
    Fdata: string;
    Fvalor: Double;
    Fmaior_venda: Double;
    Fquantidade: Integer;
  public
    property data: string read Fdata write Fdata;
    property valor: Double read Fvalor write Fvalor;
    property maior_venda: Double read Fmaior_venda write Fmaior_venda;
    property quantidade: Integer read Fquantidade write Fquantidade;
  end;

  TDashboardOsDiariasData = class
  private
    Fdata: string;
    Fvalor: Double;
    Fmaior_os: Double;
    Fquantidade: Integer;
  public
    property data: string read Fdata write Fdata;
    property valor: Double read Fvalor write Fvalor;
    property maior_os: Double read Fmaior_os write Fmaior_os;
    property quantidade: Integer read Fquantidade write Fquantidade;
  end;

  TDashboardMargemLucro = class
  private
    Fdata: string;
    Fvalor: Double;
    Fmargem_lucro: Double;
  public
    property data: string read Fdata write Fdata;
    property valor: Double read Fvalor write Fvalor;
    property margem_lucro: Double read Fmargem_lucro write Fmargem_lucro;
  end;

  TDashboardTiposPagamentos = class
  private
    Ftipo_pagamento: string;
    Fvalor: Double;
  public
    property tipo_pagamento: string read Ftipo_pagamento write Ftipo_pagamento;
    property valor: Double read Fvalor write Fvalor;
  end;

  TDashboardVendasDiariasHora = class
  private
    Fhora: string;
    Fvalor: Double;
  public
    property hora: string read Fhora write Fhora;
    property valor: Double read Fvalor write Fvalor;
  end;

  TDashboardOsDiariasHora = class
  private
    Fhora: string;
    Fvalor: Double;
  public
    property hora: string read Fhora write Fhora;
    property valor: Double read Fvalor write Fvalor;
  end;

  TDashboardController = class
  public
    class procedure Router;
    class procedure ClientesCidade(Req: THorseRequest; Res: THorseResponse);
    class procedure Movimentacoes(Req: THorseRequest; Res: THorseResponse);
    class procedure DespesasPorTipoPagamento(Req: THorseRequest; Res: THorseResponse);
    class procedure LucroVendasPorGrupo(Req: THorseRequest; Res: THorseResponse);
    class procedure VendasDiarias(Req: THorseRequest; Res: THorseResponse);
    class procedure VendasDiariasHora(Req: THorseRequest; Res: THorseResponse);
    class procedure OsDiarias(Req: THorseRequest; Res: THorseResponse);
    class procedure OsDiariasHora(Req: THorseRequest; Res: THorseResponse);
    class procedure VendasPorMargemLucro(Req: THorseRequest; Res: THorseResponse);
    class procedure OsMargemLucro(Req: THorseRequest; Res: THorseResponse);
    class procedure TiposPagamentosVendas(Req: THorseRequest; Res: THorseResponse);
    class procedure TiposPagamentosOs(Req: THorseRequest; Res: THorseResponse);
    class procedure TiposPagamentosCompras(Req: THorseRequest; Res: THorseResponse);
    class procedure TiposPagamentosRecebimentos(Req: THorseRequest; Res: THorseResponse);
    class procedure TiposPagamentosPagamentos(Req: THorseRequest; Res: THorseResponse);
  end;

implementation

uses
  UnitConnection.Model.Interfaces,
  UnitDatabase,
  UnitLegacyHelper;

procedure ExtractDateParams(Req: THorseRequest; out AStartDate, AEndDate: string);
var
  ParamName, ParamValue, QueryParams: string;
begin
  AStartDate := '';
  AEndDate := '';
  for QueryParams in Req.Query.Dictionary.Keys do
  begin
    ParamName := QueryParams.ToUpper;
    ParamValue := Req.Query.Items[QueryParams].Replace('''', '');
    if ParamName = 'STARTDATE' then
      AStartDate := ParamValue
    else if ParamName = 'ENDDATE' then
      AEndDate := ParamValue;
  end;
  if AStartDate.IsEmpty then
    AStartDate := '1900-01-01';
  if AEndDate.IsEmpty then
    AEndDate := '2100-12-31';
end;

class procedure TDashboardController.ClientesCidade(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
begin
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Open(
      'SELECT COALESCE(TRIM(CLI_CIDADE), ''NAO INFORMADA'') AS CIDADE, COUNT(CLI_CODIGO) AS CLIENTES '
      + ' FROM CLIENTES '
      + ' WHERE CLI_CIDADE IS NOT NULL AND TRIM(CLI_CIDADE) <> '''' '
      + ' GROUP BY 1 '
      + ' ORDER BY 2 DESC');

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        LItem.AddPair('cidade', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('CIDADE'), 'NAO INFORMADA'));
        LItem.AddPair('clientes', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(Query.Dataset.FindField('CLIENTES'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.DespesasPorTipoPagamento(Req: THorseRequest; Res: THorseResponse);
begin
  // Nao ha tabela equivalente confiavel para despesas avulsas no banco legado
  Res.Send<TJSONObject>(TLegacyHelper.CreateEmptyDataResponse);
end;

class procedure TDashboardController.Movimentacoes(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT m.MOV_DATA AS DATA_MOV, '
      + ' SUM(COALESCE(m.MOV_CREDITO, 0)) AS CREDITO, '
      + ' SUM(COALESCE(m.MOV_DEBITO, 0)) AS DEBITO '
      + ' FROM MOVIMENTACOES m '
      + ' WHERE (m.MOV_DATA BETWEEN :DATE1 AND :DATE2) '
      + ' GROUP BY m.MOV_DATA '
      + ' ORDER BY m.MOV_DATA');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        TLegacyHelper.AddSafeDate(LItem, 'data', Query.Dataset.FindField('DATA_MOV'));
        LItem.AddPair('credito', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('CREDITO'))));
        LItem.AddPair('debito', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('DEBITO'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.LucroVendasPorGrupo(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT COALESCE(g.GRU_NOME, ''SEM GRUPO'') AS NOME, '
      + ' SUM(CASE WHEN UPPER(COALESCE(TRIM(ve.VE_TIPO_VENDA), '''')) = ''TROCA'' THEN -COALESCE(ve.VE_VALOR, 0) ELSE COALESCE(ve.VE_VALOR, 0) END) AS VALOR, '
      + ' SUM(CASE WHEN UPPER(COALESCE(TRIM(ve.VE_TIPO_VENDA), '''')) = ''TROCA'' THEN -COALESCE(ve.VE_LUCRO, 0) ELSE COALESCE(ve.VE_LUCRO, 0) END) AS LUCRO '
      + ' FROM VENDAS v '
      + ' JOIN VEN_EST ve ON ve.VE_VEN = v.VEN_CODIGO '
      + ' JOIN PRODUTOS p ON p.PRO_CODIGO = ve.VE_PRO '
      + ' LEFT JOIN GRUPOS g ON g.GRU_CODIGO = p.PRO_GRU '
      + ' WHERE (v.VEN_DATAC IS NULL OR v.VEN_DATAC = ''01/01/1900'' OR v.VEN_DATAC = ''1900-01-01'') '
      + ' AND COALESCE(ve.VE_ESTADO, ''I'') <> ''C'' '
      + ' AND (v.VEN_DATA BETWEEN :DATE1 AND :DATE2) '
      + ' GROUP BY 1 '
      + ' ORDER BY 2 DESC');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        LItem.AddPair('nome', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('NOME'), 'SEM GRUPO'));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        LItem.AddPair('lucro', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('LUCRO'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.VendasDiarias(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT v.VEN_DATA AS DATA_VEN, '
      + ' SUM(CASE WHEN UPPER(COALESCE(TRIM(ve.VE_TIPO_VENDA), '''')) = ''TROCA'' THEN -COALESCE(ve.VE_VALOR, 0) ELSE COALESCE(ve.VE_VALOR, 0) END) AS VALOR, '
      + ' MAX(COALESCE(v.VEN_VALOR, 0)) AS MAIOR_VENDA, '
      + ' COUNT(DISTINCT v.VEN_CODIGO) AS QUANTIDADE '
      + ' FROM VENDAS v '
      + ' JOIN VEN_EST ve ON ve.VE_VEN = v.VEN_CODIGO '
      + ' WHERE (v.VEN_DATAC IS NULL OR v.VEN_DATAC = ''01/01/1900'' OR v.VEN_DATAC = ''1900-01-01'') '
      + ' AND COALESCE(ve.VE_ESTADO, ''I'') <> ''C'' '
      + ' AND (v.VEN_DATA BETWEEN :DATE1 AND :DATE2) '
      + ' GROUP BY v.VEN_DATA '
      + ' ORDER BY v.VEN_DATA');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        TLegacyHelper.AddSafeDate(LItem, 'data', Query.Dataset.FindField('DATA_VEN'));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        LItem.AddPair('maior_venda', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('MAIOR_VENDA'))));
        LItem.AddPair('quantidade', TJSONNumber.Create(TLegacyHelper.SafeFieldInteger(Query.Dataset.FindField('QUANTIDADE'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.VendasDiariasHora(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT SUBSTRING(CAST(v.VEN_HORA AS VARCHAR(15)) FROM 1 FOR 2) AS HORA, '
      + ' SUM(CASE WHEN UPPER(COALESCE(TRIM(ve.VE_TIPO_VENDA), '''')) = ''TROCA'' THEN -COALESCE(ve.VE_VALOR, 0) ELSE COALESCE(ve.VE_VALOR, 0) END) AS VALOR '
      + ' FROM VENDAS v '
      + ' JOIN VEN_EST ve ON ve.VE_VEN = v.VEN_CODIGO '
      + ' WHERE (v.VEN_DATAC IS NULL OR v.VEN_DATAC = ''01/01/1900'' OR v.VEN_DATAC = ''1900-01-01'') '
      + ' AND COALESCE(ve.VE_ESTADO, ''I'') <> ''C'' '
      + ' AND (v.VEN_DATA BETWEEN :DATE1 AND :DATE2) '
      + ' AND v.VEN_HORA IS NOT NULL '
      + ' GROUP BY 1 '
      + ' ORDER BY 1');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        LItem.AddPair('hora', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('HORA')));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.OsDiarias(Req: THorseRequest; Res: THorseResponse);
begin
  Res.Send<TJSONObject>(TLegacyHelper.CreateEmptyDataResponse);
end;

class procedure TDashboardController.OsDiariasHora(Req: THorseRequest; Res: THorseResponse);
begin
  Res.Send<TJSONObject>(TLegacyHelper.CreateEmptyDataResponse);
end;

class procedure TDashboardController.VendasPorMargemLucro(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT v.VEN_DATA AS DATA_VEN, '
      + ' SUM(CASE WHEN UPPER(COALESCE(TRIM(ve.VE_TIPO_VENDA), '''')) = ''TROCA'' THEN -COALESCE(ve.VE_VALOR, 0) ELSE COALESCE(ve.VE_VALOR, 0) END) AS VALOR, '
      + ' SUM(CASE WHEN UPPER(COALESCE(TRIM(ve.VE_TIPO_VENDA), '''')) = ''TROCA'' THEN -COALESCE(ve.VE_LUCRO, 0) ELSE COALESCE(ve.VE_LUCRO, 0) END) AS MARGEM_LUCRO '
      + ' FROM VENDAS v '
      + ' JOIN VEN_EST ve ON ve.VE_VEN = v.VEN_CODIGO '
      + ' WHERE (v.VEN_DATAC IS NULL OR v.VEN_DATAC = ''01/01/1900'' OR v.VEN_DATAC = ''1900-01-01'') '
      + ' AND COALESCE(ve.VE_ESTADO, ''I'') <> ''C'' '
      + ' AND (v.VEN_DATA BETWEEN :DATE1 AND :DATE2) '
      + ' GROUP BY v.VEN_DATA '
      + ' ORDER BY v.VEN_DATA');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        TLegacyHelper.AddSafeDate(LItem, 'data', Query.Dataset.FindField('DATA_VEN'));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        LItem.AddPair('margem_lucro', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('MARGEM_LUCRO'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.OsMargemLucro(Req: THorseRequest; Res: THorseResponse);
begin
  Res.Send<TJSONObject>(TLegacyHelper.CreateEmptyDataResponse);
end;

class procedure TDashboardController.TiposPagamentosVendas(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT COALESCE(NULLIF(TRIM(tp.TP_DESCRICAO), ''''), '
      + ' NULLIF(TRIM(tpv.TP_DESCRICAO), ''''), '
      + ' NULLIF(TRIM(r.REC_TIPO), ''''), ''OUTROS'') AS TIPO_PAGAMENTO, '
      + ' SUM(COALESCE(r.REC_VALOR, 0) + COALESCE(r.REC_JUROS, 0) - COALESCE(r.REC_DESCONTOS, 0)) AS VALOR '
      + ' FROM VENDAS v '
      + ' JOIN FATURAMENTOS f ON f.FAT_DESCRICAO = v.VEN_CODIGO AND f.FAT_TIPO = 1 '
      + ' JOIN RECEBIMENTOS r ON r.REC_FAT = f.FAT_CODIGO '
      + ' LEFT JOIN TIPO_PGM tp ON tp.TP_CODIGO = r.REC_CON '
      + ' LEFT JOIN TIPO_PGM tpv ON tpv.TP_CODIGO = v.VEN_FORMA_PGTO '
      + ' WHERE (v.VEN_DATAC IS NULL OR v.VEN_DATAC = ''01/01/1900'' OR v.VEN_DATAC = ''1900-01-01'') '
      + ' AND COALESCE(r.REC_SITUACAO, 0) < 3 '
      + ' AND (v.VEN_DATA BETWEEN :DATE1 AND :DATE2) '
      + ' GROUP BY 1 '
      + ' ORDER BY 2 DESC');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        LItem.AddPair('tipo_pagamento', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('TIPO_PAGAMENTO'), 'CARTEIRA'));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.TiposPagamentosOs(Req: THorseRequest; Res: THorseResponse);
begin
  Res.Send<TJSONObject>(TLegacyHelper.CreateEmptyDataResponse);
end;

class procedure TDashboardController.TiposPagamentosCompras(Req: THorseRequest; Res: THorseResponse);
begin
  Res.Send<TJSONObject>(TLegacyHelper.CreateEmptyDataResponse);
end;

class procedure TDashboardController.TiposPagamentosRecebimentos(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT COALESCE(NULLIF(TRIM(tp.TP_DESCRICAO), ''''), '
      + ' NULLIF(TRIM(r.REC_TIPO), ''''), ''OUTROS'') AS TIPO_PAGAMENTO, '
      + ' SUM(COALESCE(r.REC_VALOR, 0) + COALESCE(r.REC_JUROS, 0) - COALESCE(r.REC_DESCONTOS, 0)) AS VALOR '
      + ' FROM RECEBIMENTOS r '
      + ' LEFT JOIN TIPO_PGM tp ON tp.TP_CODIGO = r.REC_CON '
      + ' LEFT JOIN REC_PGM p ON p.RP_REC = r.REC_CODIGO '
      + ' WHERE COALESCE(r.REC_SITUACAO, 0) < 3 '
      + ' AND (p.RP_DATAPGM BETWEEN :DATE1 AND :DATE2 '
      + ' OR (p.RP_DATAPGM IS NULL AND r.REC_VENCIMENTO BETWEEN :DATE1 AND :DATE2)) '
      + ' GROUP BY 1 '
      + ' ORDER BY 2 DESC');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        LItem.AddPair('tipo_pagamento', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('TIPO_PAGAMENTO'), 'OUTROS'));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.TiposPagamentosPagamentos(Req: THorseRequest; Res: THorseResponse);
var
  aJson: TJSONArray;
  LResponseJSON, LItem: TJSONObject;
  Query: iQuery;
  StartDateParam, EndDateParam: string;
begin
  ExtractDateParams(Req, StartDateParam, EndDateParam);
  Query := TDatabase.Query;
  aJson := TJSONArray.Create;
  try
    Query.Add('SELECT COALESCE(p.PAG_TIPO, ''OUTROS'') AS TIPO_PAGAMENTO, '
      + ' SUM(COALESCE(p.PAG_VALOR, 0)) AS VALOR '
      + ' FROM PAGAMENTOS p '
      + ' WHERE (p.PAG_VENCIMENTO BETWEEN :DATE1 AND :DATE2) '
      + ' GROUP BY 1 '
      + ' ORDER BY 2 DESC');
    Query.AddParam('DATE1', StartDateParam);
    Query.AddParam('DATE2', EndDateParam);
    Query.Open;

    while not Query.Dataset.Eof do
    begin
      LItem := TJSONObject.Create;
      try
        LItem.AddPair('tipo_pagamento', TLegacyHelper.SafeFieldString(Query.Dataset.FindField('TIPO_PAGAMENTO'), 'OUTROS'));
        LItem.AddPair('valor', TJSONNumber.Create(TLegacyHelper.SafeFieldFloat(Query.Dataset.FindField('VALOR'))));
        aJson.Add(LItem);
      except
        LItem.Free;
        raise;
      end;
      Query.Dataset.Next;
    end;

    LResponseJSON := TJSONObject.Create;
    LResponseJSON.AddPair('data', aJson);
    Res.Send<TJSONObject>(LResponseJSON);
  except
    aJson.Free;
    raise;
  end;
end;

class procedure TDashboardController.Router;
begin
  THorse
  .Group
    .Prefix('/v1')
    .Route('/dashboard/clientes-cidade')
    .Get(ClientesCidade)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/despesas-tipo-pagamento')
    .Get(DespesasPorTipoPagamento)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/movimentacoes')
    .Get(Movimentacoes)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/vendas-diarias')
    .Get(VendasDiarias)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/vendas-diarias/hora')
    .Get(VendasDiariasHora)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/os-diarias')
    .Get(OsDiarias)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/os-diarias/hora')
    .Get(OsDiariasHora)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/vendas-margem-lucro')
    .Get(VendasPorMargemLucro)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/os-margem-lucro')
    .Get(OsMargemLucro)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/vendas-lucro-grupo')
    .Get(LucroVendasPorGrupo)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/tipos-pagamentos-vendas')
    .Get(TiposPagamentosVendas)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/tipos-pagamentos-os')
    .Get(TiposPagamentosOs)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/tipos-pagamentos-compras')
    .Get(TiposPagamentosCompras)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/tipos-pagamentos-recebimentos')
    .Get(TiposPagamentosRecebimentos)
  .&End
  .Group
    .Prefix('/v1')
    .Route('/dashboard/tipos-pagamentos-pagamentos')
    .Get(TiposPagamentosPagamentos)
  .&End;
end;

initialization

  Swagger
    .BasePath('v1')
      .Path('dashboard/clientes-cidade')
        .Tag('Dashboard')
          .Get('Clientes por Cidade', 'Retorna a quantidade de clientes agrupados por Cidade')
          .AddResponse(200,'Operacao bem Sucedida')
          .Schema(TDashboardClientesCidade).IsArray(True)
        .&End.
          AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/despesas-tipo-pagamento')
        .Tag('Dashboard')
          .Get('Despesas por Tipo Pagamento', 'Retorna as despesas agrupadas por tipo de pagamento')
          .AddResponse(200,'Operacao bem Sucedida')
        .&End.
          AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/vendas-lucro-grupo')
        .Tag('Dashboard')
          .Get('Lucros por Grupo de Venda', 'Retorna o lucro agrupadas por grupo de vendas')
          .AddResponse(200,'Operacao bem Sucedida')
        .&End.
          AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/movimentacoes')
        .Tag('Dashboard')
          .Get('Movimentacoes', 'Retorna o sumario de credito e debito agrupado por data')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardMovimentacoes).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/vendas-diarias')
        .Tag('Dashboard')
          .Get('Vendas Diarias', 'Retorna o sumario de vendas por data agrupados')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardVendasData).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/vendas-diarias/hora')
        .Tag('Dashboard')
          .Get('Vendas Diarias por Hora', 'Retorna o sumario de vendas por hora')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardVendasDiariasHora).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/os-diarias')
        .Tag('Dashboard')
          .Get('OS Diarias', 'Retorna o sumario de OS por data agrupados')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardOsDiariasData).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/os-diarias/hora')
        .Tag('Dashboard')
          .Get('OS Diarias por Hora', 'Retorna o sumario de OS por hora agrupados')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardOsDiariasHora).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/vendas-margem-lucro')
        .Tag('Dashboard')
          .Get('Margem de Lucro de Vendas', 'Retorna o sumario de faturamento e margem de lucro de vendas por data')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardMargemLucro).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/os-margem-lucro')
        .Tag('Dashboard')
          .Get('Margem de Lucro de OS', 'Retorna o sumario de faturamento e margem de lucro de OS por data')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardMargemLucro).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/tipos-pagamentos-vendas')
        .Tag('Dashboard')
          .Get('Tipos de Pagamento Vendas', 'Retorna as vendas acumuladas por tipo de pagamento')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardTiposPagamentos).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/tipos-pagamentos-os')
        .Tag('Dashboard')
          .Get('Tipos de Pagamento OS', 'Retorna as OS acumuladas por tipo de pagamento')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardTiposPagamentos).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/tipos-pagamentos-compras')
        .Tag('Dashboard')
          .Get('Tipos de Pagamento Compras', 'Retorna as compras acumuladas por tipo de pagamento')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardTiposPagamentos).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/tipos-pagamentos-recebimentos')
        .Tag('Dashboard')
          .Get('Tipos de Pagamento Recebimentos', 'Retorna as contas recebidas acumuladas por tipo de pagamento')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardTiposPagamentos).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End
      .Path('dashboard/tipos-pagamentos-pagamentos')
        .Tag('Dashboard')
          .Get('Tipos de Pagamento Pagamentos', 'Retorna as contas pagas acumuladas por tipo de pagamento')
          .AddResponse(200, 'Operacao bem Sucedida')
          .Schema(TDashboardTiposPagamentos).IsArray(True)
        .&End
          .AddResponse(500)
        .&End
      .&End
    .&End;

end.
