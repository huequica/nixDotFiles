# lamy-nix

## 端末名

yukihana-lamy (Proxmox VE) 上の LXC。Claude のリモートコントロールを常駐させる用途

## 型番

none

## Setup

### 1. テンプレートのビルドと転送

1. `nix build .#nixosConfigurations.lamy-nix.config.system.build.tarball`
2. `scp result/tarball/*.tar.xz root@<yukihana-lamy>:/var/lib/vz/template/cache/lamy-nix.tar.xz`

### 2. LXC の作成

yukihana-lamy の root で実行する

```bash
pct create $(pvesh get /cluster/nextid) local:vztmpl/lamy-nix.tar.xz \
  --hostname lamy-nix \
  --ostype nixos \
  --unprivileged 1 \
  --features nesting=1,keyctl=1 \
  --cores 2 --memory 2048 --swap 512 \
  --rootfs local-lvm:64 \
  --net0 name=eth0,bridge=vmbr0,firewall=1,ip=192.168.100.22/24,gw=192.168.100.1,ip6=dhcp \
  --onboot 1 \
  --start 1
```

- `keyctl=1` は非特権コンテナで Docker を動かすために必要

## 設定の反映

`nixos-rebuild switch --flake .#lamy-nix --target-host root@192.168.100.22`

### Home

LXC 内の huequica で実行する

1. `git clone https://github.com/huequica/nixDotFiles .nixDotFiles`
2. `nix develop`
3. `nh home switch . -b backup`
    - 初回ログイン時に fish が作る `config.fish` と衝突するため、退避させる

1Password がないため、コミット署名は無効にしている

### Claude のリモートコントロール

`claude-remote-control` (systemd の user service) が `~/workspace` で常駐する。初回だけ LXC 内で承認が必要

1. `claude auth login`
2. `systemctl --user stop claude-remote-control`
3. `cd ~/workspace && claude remote-control` でフォルダーの信頼と有効化の確認に答え、起動したら `Ctrl+C` で止める
4. `systemctl --user start claude-remote-control`

ログは `journalctl --user -u claude-remote-control` で確認する
