import hmac
import hashlib
import base64
import json
import time
import subprocess
import urllib.request
import urllib.error
import sys

JWT_SECRET = "Portal@3694_05557971000150"

def base64url_encode(data: bytes) -> str:
    return base64.urlsafe_b64encode(data).decode("utf-8").rstrip("=")

def create_jwt(payload: dict, secret: str = JWT_SECRET) -> str:
    header = {"alg": "HS256", "typ": "JWT"}
    h_b64 = base64url_encode(json.dumps(header).encode("utf-8"))
    p_b64 = base64url_encode(json.dumps(payload).encode("utf-8"))
    msg = f"{h_b64}.{p_b64}".encode("utf-8")
    sig = hmac.new(secret.encode("utf-8"), msg, hashlib.sha256).digest()
    sig_b64 = base64url_encode(sig)
    return f"{h_b64}.{p_b64}.{sig_b64}"

def request(url: str, token: str = None):
    req = urllib.request.Request(url)
    if token:
        req.add_header("Authorization", f"Bearer {token}")
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, resp.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8")
    except Exception as e:
        return -1, str(e)

def main():
    now = int(time.time())
    token_valid = create_jwt({"sub": "user123", "iss": "Portal.com", "iat": now, "exp": now + 3600})
    token_expired = create_jwt({"sub": "user123", "iss": "Portal.com", "iat": now - 3600, "exp": now - 60})
    token_invalid_secret = create_jwt({"sub": "user123", "iss": "Portal.com", "exp": now + 3600}, "wrong_secret")

    exe_path = r"dist\TestServer.exe"
    print(f"Iniciando TestServer: {exe_path} ...")
    proc = subprocess.Popen([exe_path], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    time.sleep(1.5)

    base = "http://127.0.0.1:9099"
    tests = [
        # Rotas publicas
        ("Rota Publica /ping (sem token)", "/ping", None, 200),
        ("Rota Publica /ping (com token valido)", "/ping", token_valid, 200),

        # Sem token (deve retornar 401 Unauthorized em rotas protegidas)
        ("Sem Token -> /v1/produtos", "/v1/produtos", None, 401),
        ("Sem Token -> /v1/clientes", "/v1/clientes", None, 401),
        ("Sem Token -> /v1/vendas", "/v1/vendas", None, 401),
        ("Sem Token -> /v1/dashboard/clientes-cidade", "/v1/dashboard/clientes-cidade", None, 401),
        ("Sem Token -> /v1/dashboard/vendas-diarias", "/v1/dashboard/vendas-diarias", None, 401),
        ("Sem Token -> /v1/dashboard/despesas-tipo-pagamento", "/v1/dashboard/despesas-tipo-pagamento", None, 401),
        ("Sem Token -> /v1/movimentacoes", "/v1/movimentacoes", None, 401),
        ("Sem Token -> /v1/recebimentos", "/v1/recebimentos", None, 401),
        ("Sem Token -> /v1/os", "/v1/os", None, 401),

        # Token Invalido / Expirado (deve retornar 401 Unauthorized)
        ("Token Assinatura Invalida -> /v1/produtos", "/v1/produtos", token_invalid_secret, 401),
        ("Token Assinatura Invalida -> /v1/clientes", "/v1/clientes", token_invalid_secret, 401),
        ("Token Expirado -> /v1/produtos", "/v1/produtos", token_expired, 401),
        ("Token Expirado -> /v1/vendas", "/v1/vendas", token_expired, 401),

        # Token Valido do Portal (Padrao HorseJWT: todas as rotas protegidas liberadas para token autenticado)
        ("Token Valido -> /v1/produtos", "/v1/produtos", token_valid, 200),
        ("Token Valido -> /v1/produtos/123", "/v1/produtos/123", token_valid, 200),
        ("Token Valido -> /v1/clientes", "/v1/clientes", token_valid, 200),
        ("Token Valido -> /v1/clientes/5", "/v1/clientes/5", token_valid, 200),
        ("Token Valido -> /v1/clientes/5/valor-devedor", "/v1/clientes/5/valor-devedor", token_valid, 200),
        ("Token Valido -> /v1/vendas", "/v1/vendas", token_valid, 200),
        ("Token Valido -> /v1/vendas/10", "/v1/vendas/10", token_valid, 200),
        ("Token Valido -> /v1/dashboard/clientes-cidade", "/v1/dashboard/clientes-cidade", token_valid, 200),
        ("Token Valido -> /v1/dashboard/vendas-diarias", "/v1/dashboard/vendas-diarias", token_valid, 200),
        ("Token Valido -> /v1/dashboard/despesas-tipo-pagamento", "/v1/dashboard/despesas-tipo-pagamento", token_valid, 200),
        ("Token Valido -> /v1/movimentacoes", "/v1/movimentacoes", token_valid, 200),
        ("Token Valido -> /v1/recebimentos", "/v1/recebimentos", token_valid, 200),
        ("Token Valido -> /v1/os", "/v1/os", token_valid, 200),
    ]

    passed = 0
    failed = 0

    print("=" * 80)
    print("  EXECUTANDO BATERIA DE TESTES: VALIDACAO E AUTENTICACAO PADRONIZADA (HorseJWT)")
    print("=" * 80)

    for desc, path, tok, expected in tests:
        url = base + path
        status, body = request(url, tok)
        if status == expected:
            passed += 1
            print(f"  [PASS] {desc:<55} | HTTP {status} (Esperado {expected})")
        else:
            failed += 1
            print(f"  [FAIL] {desc:<55} | HTTP {status} (Esperado {expected}) - Body: {body}")

    print("=" * 80)
    print(f"  TOTAL DE TESTES: {passed + failed} | PASSOU: {passed} | FALHOU: {failed}")
    print("=" * 80)

    proc.terminate()
    proc.kill()

    sys.exit(0 if failed == 0 else 1)

if __name__ == "__main__":
    main()
