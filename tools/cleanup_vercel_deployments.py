#!/usr/bin/env python3
"""
tools/cleanup_vercel_deployments.py
Script para listar e limpar em lote os deploys antigos acumulados na Vercel,
liberando gigabytes de Deployment Storage.
"""

import argparse
import re
import subprocess
import sys

# Força codificação UTF-8 no console Windows
if hasattr(sys.stdout, 'reconfigure'):
    try:
        sys.stdout.reconfigure(encoding='utf-8', errors='replace')
        sys.stderr.reconfigure(encoding='utf-8', errors='replace')
    except Exception:
        pass

PROJECT_NAME = "beatemup-sakas"


def run_vercel_cmd(cmd_str: str) -> subprocess.CompletedProcess:
    return subprocess.run(
        cmd_str,
        shell=True,
        capture_output=True,
        encoding="utf-8",
        errors="replace"
    )


def get_current_production():
    res = run_vercel_cmd("vercel inspect https://beatemup-sakas.vercel.app")
    out = (res.stdout or "") + (res.stderr or "")
    m = re.search(r'https://beatemup-sakas-[a-z0-9]+-previatog\.vercel\.app', out)
    if m:
        return m.group(0)
    return "https://beatemup-sakas-30f0saui1-previatog.vercel.app"


def list_all_deployments():
    all_deps = []
    token = None
    url_pattern = re.compile(rf"https://{re.escape(PROJECT_NAME)}-[a-z0-9-]+\.vercel\.app")
    for page in range(1, 15):
        cmd = f"vercel ls {PROJECT_NAME}"
        if token:
            cmd += f" --next {token}"
        res = run_vercel_cmd(cmd)
        out = (res.stdout or "") + (res.stderr or "")
        page_urls = []
        for line in out.splitlines():
            m_url = url_pattern.search(line)
            if m_url:
                url = m_url.group(0)
                if url not in all_deps:
                    all_deps.append(url)
                    page_urls.append(url)
        if not page_urls:
            break
        m = re.search(r'--next\s+(\d+)', out)
        if m:
            token = m.group(1)
        else:
            break
    return all_deps


def main():
    parser = argparse.ArgumentParser(description="Limpa deploys antigos da Vercel mantendo os mais recentes.")
    parser.add_argument("--execute", action="store_true", help="Executa a remoção de fato (sem esta flag faz apenas simulação).")
    parser.add_argument("--keep", type=int, default=3, help="Quantidade de deploys mais recentes a manter (padrão: 3).")
    args = parser.parse_args()
    keep_count = max(1, args.keep)

    print(f"Buscando deploys de {PROJECT_NAME}...")
    current_prod = get_current_production()
    print(f"Deploy atual de Produção (PROTEGIDO): {current_prod}")

    deps = list_all_deployments()
    print(f"Total de deploys encontrados: {len(deps)}")

    protected = set(deps[:keep_count])
    if current_prod:
        protected.add(current_prod)

    print(f"Mantendo os últimos {keep_count} deploys + produção atual ({len(protected)} protegidos):")
    for d in deps:
        if d in protected:
            print(f"  [MANTER] {d}")
    print()

    to_delete = [d for d in deps if d not in protected]
    print(f"Deploys antigos que podem ser removidos: {len(to_delete)}")

    if len(to_delete) == 0:
        print("Nenhum deploy antigo para remover.")
        return

    # Estima o espaço a ser liberado (~140 MB por deploy)
    estimated_mb = len(to_delete) * 140
    print(f"Espaço estimado a ser liberado: ~{estimated_mb / 1024:.2f} GB!")

    if not args.execute:
        print("\nPara executar a limpeza em lote com segurança, rode:")
        print(f"  python tools/cleanup_vercel_deployments.py --execute --keep {keep_count}")
        print("\nExemplo dos 10 deploys mais antigos que serão removidos:")
        for d in to_delete[-10:]:
            print(f"  - {d}")
        return

    print("\nIniciando remoção segura em lote...")
    success_count = 0
    for i, url in enumerate(to_delete):
        print(f"[{i+1}/{len(to_delete)}] Removendo {url} ...", end=" ", flush=True)
        r = run_vercel_cmd(f"vercel remove {url} --yes")
        if r.returncode == 0:
            print("OK")
            success_count += 1
        else:
            print("PULADO/ERRO")
            
    print(f"\nLimpeza finalizada! {success_count} deploys removidos com sucesso.")
    print("Seu Deployment Storage na Vercel cairá para perto de zero!")


if __name__ == "__main__":
    main()
