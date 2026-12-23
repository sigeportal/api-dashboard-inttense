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
    return base64.urlsafe_b64encode(data).decode('utf-8').rstrip('=')

def create_jwt(payload: dict, secret: str = JWT_SECRET) -> str:
    header = {"alg": "HS256", "typ": "JWT"}
    h_b64 = base64url_encode(json.dumps(header).encode('utf-8'))
    p_b64 = base64url_encode(json.dumps(payload).encode('utf-8'))
    msg = f"{h_b64}.{p_b64}".encode('utf-8')
    sig = hmac.new(secret.encode('utf-8'), msg, hashlib.sha256).digest()
    sig_b64 = base64url_encode(sig)
    return f"{h_b64}.{p_b64}.{sig_b64}"

def request(url: str, token: str = None):
    req = urllib.request.Request(url)
    if token:
        req.add_header("Authorization", f"Bearer {token}")
    try:
        with urllib.request.urlopen(req) as resp:
            return resp.status, resp.read().decode('utf-8')
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode('utf-8')
    except Exception as e:
        return -1, str(e)

def main():
    now = int(time.time())
    token_p0 = create_jwt({"plano": 0, "exp": now + 3600})
    token_p1 = create_jwt({"plano": 1, "exp": now + 3600})
    token_p2 = create_jwt({"plano": 2, "exp": now + 3600})
    token_no_plano = create_jwt({"user": "tester", "exp": now + 3600})
    token_invalid_sig = create_jwt({"plano": 2, "exp": now + 3600}, "wrong_secret")

    exe_path = r"dist\TestServer.exe"
    print(f"Iniciando TestServer: {exe_path} ...")
    proc = subprocess.Popen([exe_path], stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    time.sleep(1.5)

    base = "http://127.0.0.1:9099"
    tests = [
        # Public
        ("Rota Pública", "/ping", None, 200),
        ("Rota Pública c/ Token 0", "/ping", token_p0, 200),
        
        # Sem token / Token Invalido
        ("Sem Token -> /v1/produtos", "/v1/produtos", None, 401),
        ("Sem Token -> /v1/clientes", "/v1/clientes", None, 401),
        ("Token Assinatura Invalida", "/v1/produtos", token_invalid_sig, 401),

        # Plano 0 (Apenas Produtos)
        ("Plano 0 -> /v1/produtos", "/v1/produtos", token_p0, 200),
        ("Plano 0 -> /v1/produtos/123", "/v1/produtos/123", token_p0, 200),
        ("Plano 0 -> /v1/clientes", "/v1/clientes", token_p0, 403),
        ("Plano 0 -> /v1/clientes/5/valor-devedor", "/v1/clientes/5/valor-devedor", token_p0, 403),
        ("Plano 0 -> /v1/dashboard/clientes-cidade", "/v1/dashboard/clientes-cidade", token_p0, 403),
        ("Plano 0 -> /v1/dashboard/vendas-diarias", "/v1/dashboard/vendas-diarias", token_p0, 403),
        ("Plano 0 -> /v1/dashboard/despesas-tipo-pagamento", "/v1/dashboard/despesas-tipo-pagamento", token_p0, 403),
        ("Plano 0 -> /v1/vendas", "/v1/vendas", token_p0, 403),
        ("Plano 0 -> /v1/os", "/v1/os", token_p0, 403),
        ("Plano 0 -> /v1/movimentacoes", "/v1/movimentacoes", token_p0, 403),
        ("Plano 0 -> /v1/recebimentos", "/v1/recebimentos", token_p0, 403),

        # Plano 1 (Produtos, Clientes, Clientes por Cidade)
        ("Plano 1 -> /v1/produtos", "/v1/produtos", token_p1, 200),
        ("Plano 1 -> /v1/produtos/123", "/v1/produtos/123", token_p1, 200),
        ("Plano 1 -> /v1/clientes", "/v1/clientes", token_p1, 200),
        ("Plano 1 -> /v1/clientes/5/valor-devedor", "/v1/clientes/5/valor-devedor", token_p1, 200),
        ("Plano 1 -> /v1/dashboard/clientes-cidade", "/v1/dashboard/clientes-cidade", token_p1, 200),
        ("Plano 1 -> /v1/dashboard/vendas-diarias", "/v1/dashboard/vendas-diarias", token_p1, 403),
        ("Plano 1 -> /v1/dashboard/despesas-tipo-pagamento", "/v1/dashboard/despesas-tipo-pagamento", token_p1, 403),
        ("Plano 1 -> /v1/vendas", "/v1/vendas", token_p1, 403),
        ("Plano 1 -> /v1/os", "/v1/os", token_p1, 403),
        ("Plano 1 -> /v1/movimentacoes", "/v1/movimentacoes", token_p1, 403),
        ("Plano 1 -> /v1/recebimentos", "/v1/recebimentos", token_p1, 403),

        # Plano 2 (Acesso Geral / Admin)
        ("Plano 2 -> /v1/produtos", "/v1/produtos", token_p2, 200),
        ("Plano 2 -> /v1/clientes", "/v1/clientes", token_p2, 200),
        ("Plano 2 -> /v1/clientes/5/valor-devedor", "/v1/clientes/5/valor-devedor", token_p2, 200),
        ("Plano 2 -> /v1/dashboard/clientes-cidade", "/v1/dashboard/clientes-cidade", token_p2, 200),
        ("Plano 2 -> /v1/dashboard/vendas-diarias", "/v1/dashboard/vendas-diarias", token_p2, 200),
        ("Plano 2 -> /v1/dashboard/despesas-tipo-pagamento", "/v1/dashboard/despesas-tipo-pagamento", token_p2, 200),
        ("Plano 2 -> /v1/vendas", "/v1/vendas", token_p2, 200),
        ("Plano 2 -> /v1/os", "/v1/os", token_p2, 200),
        ("Plano 2 -> /v1/movimentacoes", "/v1/movimentacoes", token_p2, 200),
        ("Plano 2 -> /v1/recebimentos", "/v1/recebimentos", token_p2, 200),

        # Token sem campo 'plano' (deve assumir 0)
        ("Sem claim 'plano' -> /v1/produtos", "/v1/produtos", token_no_plano, 200),
        ("Sem claim 'plano' -> /v1/clientes", "/v1/clientes", token_no_plano, 403),
        ("Sem claim 'plano' -> /v1/vendas", "/v1/vendas", token_no_plano, 403),
    ]

    passed = 0
    failed = 0

    print("=" * 80)
    print("  EXECUTANDO BATERIA DE TESTES DE VALIDAÇÃO DE PERFIS (RBAC)")
    print("=" * 80)

    for desc, path, tok, expected in tests:
        url = base + path
        status, body = request(url, tok)
        
        # Validacao adicional de mensagem de erro em 403
        msg_ok = True
        if expected == 403:
            try:
                body_json = json.loads(body)
                if body_json.get("error") != "Acesso Negado":
                    msg_ok = False
            except:
                msg_ok = False

        if status == expected and msg_ok:
            passed += 1
            print(f"  [PASS] {desc:<45} | HTTP {status} (Esperado {expected})")
        else:
            failed += 1
            print(f"  [FAIL] {desc:<45} | HTTP {status} (Esperado {expected}) - Body: {body}")

    print("=" * 80)
    print(f"  TOTAL DE TESTES: {passed + failed} | PASSOU: {passed} | FALHOU: {failed}")
    print("=" * 80)

    proc.terminate()
    proc.kill()

    sys.exit(0 if failed == 0 else 1)

if __name__ == "__main__":
    main()

