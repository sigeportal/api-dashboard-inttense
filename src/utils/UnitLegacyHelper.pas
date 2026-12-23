unit UnitLegacyHelper;

interface

uses
  System.SysUtils,
  System.Classes,
  System.JSON,
  System.DateUtils,
  Data.DB;

type
  TLegacyHelper = class
  public
    class function CreateMeta(ATotal, APagina, ALimite: Integer): TJSONObject;
    class function CreatePaginatedResponse(AData: TJSONArray; ATotal, APagina, ALimite: Integer): TJSONObject;
    class function CreateEmptyPaginatedResponse(APagina, ALimite: Integer): TJSONObject;
    class function CreateEmptyDataResponse: TJSONObject;

    class function SafeFieldString(AField: TField; const ADefault: string = ''): string;
    class function SafeFieldFloat(AField: TField; const ADefault: Double = 0.0): Double;
    class function SafeFieldInteger(AField: TField; const ADefault: Integer = 0): Integer;
    class function SafeFieldDateStr(AField: TField): string;
    class function SafeFieldTimeStr(AField: TField): string;
    class function SafeFieldDateTimeStr(AField: TField): string;
    class function SafeFieldDateSerial(AField: TField): Double;
    class function SafeFieldTimeSerial(AField: TField): Double;

    class procedure AddSafeString(AJSON: TJSONObject; const AKey: string; AField: TField);
    class procedure AddSafeNumber(AJSON: TJSONObject; const AKey: string; AField: TField);
    class procedure AddSafeFloat(AJSON: TJSONObject; const AKey: string; AField: TField);
    class procedure AddSafeDate(AJSON: TJSONObject; const AKey: string; AField: TField);
    class procedure AddSafeTime(AJSON: TJSONObject; const AKey: string; AField: TField);
  end;

implementation

{ TLegacyHelper }

class function TLegacyHelper.CreateMeta(ATotal, APagina, ALimite: Integer): TJSONObject;
var
  LPaginas: Integer;
begin
  if ALimite > 0 then
  begin
    LPaginas := ATotal div ALimite;
    if (ATotal mod ALimite) > 0 then
      Inc(LPaginas);
  end
  else
    LPaginas := 1;

  if LPaginas = 0 then
    LPaginas := 1;

  if APagina < 1 then
    APagina := 1;

  Result := TJSONObject.Create;
  Result.AddPair('total', TJSONNumber.Create(ATotal));
  Result.AddPair('pages', TJSONNumber.Create(LPaginas));
  Result.AddPair('currentPage', TJSONNumber.Create(APagina));
  Result.AddPair('limit', TJSONNumber.Create(ALimite));
end;

class function TLegacyHelper.CreatePaginatedResponse(AData: TJSONArray; ATotal, APagina, ALimite: Integer): TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('data', AData);
  Result.AddPair('meta', CreateMeta(ATotal, APagina, ALimite));
end;

class function TLegacyHelper.CreateEmptyPaginatedResponse(APagina, ALimite: Integer): TJSONObject;
begin
  Result := CreatePaginatedResponse(TJSONArray.Create, 0, APagina, ALimite);
end;

class function TLegacyHelper.CreateEmptyDataResponse: TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.AddPair('data', TJSONArray.Create);
end;

class function TLegacyHelper.SafeFieldString(AField: TField; const ADefault: string = ''): string;
begin
  if (AField = nil) or AField.IsNull then
    Result := ADefault
  else
    Result := Trim(AField.AsString);
end;

class function TLegacyHelper.SafeFieldFloat(AField: TField; const ADefault: Double = 0.0): Double;
begin
  if (AField = nil) or AField.IsNull then
    Result := ADefault
  else
    Result := AField.AsFloat;
end;

class function TLegacyHelper.SafeFieldInteger(AField: TField; const ADefault: Integer = 0): Integer;
begin
  if (AField = nil) or AField.IsNull then
    Result := ADefault
  else
    Result := AField.AsInteger;
end;

class function TLegacyHelper.SafeFieldDateStr(AField: TField): string;
begin
  if (AField = nil) or AField.IsNull or (AField.AsDateTime = 0) then
    Result := ''
  else
    Result := FormatDateTime('yyyy-mm-dd', AField.AsDateTime);
end;

class function TLegacyHelper.SafeFieldTimeStr(AField: TField): string;
begin
  if (AField = nil) or AField.IsNull then
    Result := ''
  else if AField.DataType in [ftTime, ftTimeStamp, ftDateTime] then
    Result := FormatDateTime('hh:nn:ss', AField.AsDateTime)
  else
    Result := Trim(AField.AsString);
end;

class function TLegacyHelper.SafeFieldDateTimeStr(AField: TField): string;
begin
  if (AField = nil) or AField.IsNull or (AField.AsDateTime = 0) then
    Result := ''
  else
    Result := FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', AField.AsDateTime);
end;

class function TLegacyHelper.SafeFieldDateSerial(AField: TField): Double;
var
  LDate: TDateTime;
begin
  if (AField = nil) or AField.IsNull then
    Exit(0.0);

  if AField.DataType in [ftDate, ftDateTime, ftTimeStamp] then
    Result := Trunc(AField.AsDateTime)
  else if TryStrToDate(AField.AsString, LDate) then
    Result := Trunc(LDate)
  else
    Result := AField.AsFloat;
end;

class function TLegacyHelper.SafeFieldTimeSerial(AField: TField): Double;
var
  LTime: TDateTime;
  LVal: Double;
begin
  if (AField = nil) or AField.IsNull then
    Exit(0.0);

  if AField.DataType in [ftTime, ftDateTime, ftTimeStamp] then
  begin
    LVal := Frac(AField.AsDateTime);
    if LVal = 0.0 then
      LVal := AField.AsDateTime;
    Result := LVal;
  end
  else if TryStrToTime(AField.AsString, LTime) then
    Result := Frac(LTime)
  else
    Result := AField.AsFloat;
end;

class procedure TLegacyHelper.AddSafeString(AJSON: TJSONObject; const AKey: string; AField: TField);
begin
  if (AField = nil) or AField.IsNull then
    AJSON.AddPair(AKey, TJSONNull.Create)
  else
    AJSON.AddPair(AKey, Trim(AField.AsString));
end;

class procedure TLegacyHelper.AddSafeNumber(AJSON: TJSONObject; const AKey: string; AField: TField);
begin
  if (AField = nil) or AField.IsNull then
    AJSON.AddPair(AKey, TJSONNumber.Create(0))
  else
    AJSON.AddPair(AKey, TJSONNumber.Create(AField.AsInteger));
end;

class procedure TLegacyHelper.AddSafeFloat(AJSON: TJSONObject; const AKey: string; AField: TField);
begin
  if (AField = nil) or AField.IsNull then
    AJSON.AddPair(AKey, TJSONNumber.Create(0.0))
  else
    AJSON.AddPair(AKey, TJSONNumber.Create(AField.AsFloat));
end;

class procedure TLegacyHelper.AddSafeDate(AJSON: TJSONObject; const AKey: string; AField: TField);
begin
  if (AField = nil) or AField.IsNull or (AField.AsDateTime = 0) then
    AJSON.AddPair(AKey, TJSONNull.Create)
  else
    AJSON.AddPair(AKey, FormatDateTime('yyyy-mm-dd', AField.AsDateTime));
end;

class procedure TLegacyHelper.AddSafeTime(AJSON: TJSONObject; const AKey: string; AField: TField);
var
  LTimeStr: string;
begin
  LTimeStr := SafeFieldTimeStr(AField);
  if LTimeStr.IsEmpty then
    AJSON.AddPair(AKey, TJSONNull.Create)
  else
    AJSON.AddPair(AKey, LTimeStr);
end;

end.
