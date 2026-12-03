# docker-lab

Laboratório reproduzível para estudar **Docker**, da instalação à preparação para a certificação **DCA (Docker Certified Associate)**, até um projeto final com Docker e Kubernetes. Com um único `vagrant up` você obtém um cluster de máquinas virtuais Linux (Debian e AlmaLinux) sobre **KVM/libvirt**, pronto para receber o Docker Engine.

Este repositório é o ambiente prático do **Manual Docker: do zero à certificação DCA**.

## Sumário

- [Visão geral](#visão-geral)
- [Topologia](#topologia)
- [Requisitos](#requisitos)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Início rápido](#início-rápido)
- [Acesso às máquinas](#acesso-às-máquinas)
- [Comandos úteis](#comandos-úteis)
- [Como o laboratório está organizado](#como-o-laboratório-está-organizado)
- [Solução de problemas](#solução-de-problemas)
- [Segurança](#segurança)
- [Roadmap do manual](#roadmap-do-manual)
- [Contribuindo](#contribuindo)
- [Licença](#licença)
- [Referências](#referências)

## Visão geral

| Item | Escolha |
| ---- | ------- |
| Virtualização | KVM + libvirt (provider `libvirt` do Vagrant) |
| Automação | Vagrant (`Vagrantfile` em Ruby) e `provision.sh` |
| Sistemas | Debian 12 (`bookworm`) e AlmaLinux 8 (família RHEL) |
| Rede | Rede privada `192.168.200.0/24` entre as VMs |
| Docker | **Instalado manualmente**, de propósito: a ideia é aprender cada passo |

Duas famílias de distribuição permitem praticar as **duas formas de instalação** do Docker Engine (script de conveniência e repositório oficial) em Debian e em RHEL-like.

## Topologia

| VM | Sistema | vCPU | RAM | IP | Função |
| -- | ------- | ---- | --- | -- | ------ |
| `master` | Debian 12 | 2 | 2 GB | `192.168.200.10` | Manager do Swarm / nó de controle |
| `node01` | Debian 12 | 2 | 2 GB | `192.168.200.21` | Worker |
| `node02` | AlmaLinux 8 | 1 | 1 GB | `192.168.200.22` | Worker (família RHEL) |
| `registry` | Debian 12 | 2 | 2 GB | `192.168.200.50` | Registry privado (usado nos capítulos seguintes) |

Todas as máquinas usam o domínio `docker-lab.example` (por exemplo, `master.docker-lab.example`).

> O capítulo 1 usa apenas `master`, `node01` e `node02`. A VM `registry` só é necessária a partir dos capítulos que tratam de registries privados.

## Requisitos

**Hardware (máquina host)**

- CPU com virtualização por hardware (Intel VT-x ou AMD-V) **habilitada na BIOS/UEFI**
- 8 GB de RAM (16 GB recomendado); com pouca memória, suba uma VM por vez
- 40 GB livres em disco
- Acesso à internet (download das boxes e dos pacotes)

**Software (máquina host)**

- Linux com **KVM/libvirt** (os comandos abaixo são para Debian/Ubuntu)
- [Vagrant](https://developer.hashicorp.com/vagrant/install) com o plugin `vagrant-libvirt`
- `virt-manager` (opcional, interface gráfica)
- Git

Confirme o suporte à virtualização:

```bash
grep -E --color '(vmx|svm)' /proc/cpuinfo
```

Se a saída trouxer `vmx` ou `svm`, a CPU oferece suporte.

### Preparando o host (Debian/Ubuntu)

A explicação detalhada de cada pacote está no **Capítulo 1** do manual. Em resumo:

```bash
# KVM, libvirt e virt-manager
sudo apt update
sudo apt install -y qemu-system-x86 libvirt-daemon-system libvirt-clients libvirt-daemon \
  virtinst bridge-utils libosinfo-bin libguestfs-tools virt-manager

# Pacotes necessários ao plugin vagrant-libvirt
sudo apt install -y libvirt-dev nfs-kernel-server rsync build-essential

# Permissões e serviço (encerre a sessão e entre de novo depois)
sudo usermod -aG libvirt,kvm $USER
sudo systemctl enable --now libvirtd
```

Instale o Vagrant pelo repositório da HashiCorp (veja as instruções oficiais em <https://developer.hashicorp.com/vagrant/install>) e, em seguida, o plugin:

```bash
vagrant --version
vagrant plugin install vagrant-libvirt
```

Se a rede padrão da libvirt estiver parada:

```bash
virsh net-start default
virsh net-autostart default
```

## Estrutura do repositório

```text
docker-lab/
├── Vagrantfile      # Define as VMs: imagem, CPU, RAM, IP e provisionamento
├── provision.sh     # Executado dentro de cada VM no primeiro `vagrant up`
├── imagens/         # Imagens usadas na documentação
├── recursos/        # Materiais de apoio do laboratório
├── .gitignore       # Ignora .vagrant/ e as chaves SSH locais
├── LICENSE
└── README.md
```

> Na sua cópia local existe também a pasta `file/`, com o par de chaves SSH opcional (`key` e `key.pub`). Ela **não é versionada**: o `.gitignore` a mantém fora do repositório.

| Arquivo | O que faz |
| ------- | --------- |
| `Vagrantfile` | Declara as quatro máquinas em um mapa Ruby e as cria em laço. Define hostname, rede privada e recursos de cada uma |
| `provision.sh` | Escreve o `/etc/hosts` com todas as VMs do laboratório e instala `ca-certificates` e `curl` (e `gnupg` no Debian), conforme a família da distribuição |
| `.gitignore` | Mantém fora do repositório o estado local do Vagrant (`.vagrant/`) e as chaves SSH (`file/`, `key`, `key.pub`) |
| `imagens/` | Imagens e capturas de tela usadas na documentação |
| `recursos/` | Materiais de apoio do laboratório |

## Início rápido

**1. Clone o repositório**

```bash
git clone https://github.com/leopoldinochalambua/docker-lab.git
cd docker-lab
```

**2. Baixe as boxes para o provider `libvirt`**

```bash
vagrant box add debian/bookworm64 --provider libvirt
vagrant box add almalinux/8 --provider libvirt
vagrant box list
```

**3. (Opcional) Resolva os nomes no seu computador**

Para acessar as VMs pelo nome, acrescente ao arquivo `/etc/hosts` do host:

```text
# Docker Lab
192.168.200.10  master.docker-lab.example
192.168.200.21  node01.docker-lab.example
192.168.200.22  node02.docker-lab.example
192.168.200.50  registry.docker-lab.example
```

No Windows o arquivo é `C:\Windows\System32\drivers\etc\hosts`.

**4. Suba as máquinas**

```bash
vagrant up master node01 node02
vagrant status
```

Na primeira execução o Vagrant cria as VMs e roda o `provision.sh`. Para subir também o registry, use `vagrant up registry` (ou `vagrant up` para todas).

> Não execute `vagrant init`: o `Vagrantfile` já existe e o comando falharia.

**5. Entre em uma VM**

```bash
vagrant ssh node01
cat /etc/os-release
```

O próximo passo é instalar o Docker Engine, seguindo o Capítulo 1 do manual.

## Acesso às máquinas

| Item | Valor |
| ---- | ----- |
| Usuário | `vagrant` |
| Senha | `vagrant` |
| Acesso recomendado | `vagrant ssh <nome>`, dentro da pasta do `Vagrantfile` |

## Comandos úteis

| Comando | Descrição |
| ------- | --------- |
| `vagrant up [nome]` | Cria e inicia as VMs (baixa a box e provisiona na primeira vez) |
| `vagrant status` | Mostra o estado das VMs |
| `vagrant ssh <nome>` | Abre um terminal na VM |
| `vagrant halt [nome]` | Desliga a VM com segurança |
| `vagrant reload [nome]` | Reinicia a VM relendo o `Vagrantfile` (após mudar CPU, RAM ou rede) |
| `vagrant provision [nome]` | Reexecuta o `provision.sh` sem reiniciar |
| `vagrant suspend` / `vagrant resume` | Pausa e retoma salvando o estado em disco |
| `vagrant destroy -f` | Apaga as VMs e seus discos (o `Vagrantfile` permanece) |
| `vagrant box list` | Lista as boxes baixadas |

Para encerrar o dia de estudo, use `vagrant halt`. Use `vagrant destroy -f` apenas quando quiser recomeçar do zero.

## Como o laboratório está organizado

- **Reprodutível:** toda a infraestrutura está descrita em texto e versionada. Qualquer pessoa obtém o mesmo ambiente com `vagrant up`.
- **Docker fora do provisionamento:** o `provision.sh` prepara apenas o sistema (nomes e utilitários). A instalação do Docker é manual nos primeiros capítulos para que cada etapa seja compreendida; a automação virá nos capítulos seguintes.
- **Duas famílias de SO:** `master` e `node01` (Debian) e `node02` (AlmaLinux) permitem comparar `apt` e `dnf`, e os dois métodos de instalação do Docker.
- **Rede privada fixa:** cada VM tem IP estático em `192.168.200.0/24`, o que facilita o Swarm, o registry e o monitoramento nos módulos futuros.

## Solução de problemas

| Sintoma | Causa provável | Solução |
| ------- | -------------- | ------- |
| `vagrant up` trava ou dá *timeout* | Virtualização desativada ou pouca RAM | Revise VT-x/AMD-V na BIOS e feche aplicativos pesados; suba uma VM por vez |
| `default network is not active` | Rede padrão da libvirt parada | `virsh net-start default` e `virsh net-autostart default` |
| `Permission denied` ao usar `virsh` ou `virt-manager` | Usuário fora dos grupos `libvirt`/`kvm` | `sudo usermod -aG libvirt,kvm $USER` e novo login |
| Alerta `[fog][WARNING] ...libvirt_ip_command` | Aviso do plugin | Pode ser ignorado: não é um erro |
| Mudou CPU, RAM ou rede no `Vagrantfile` e nada mudou | A VM ainda usa a configuração antiga | `vagrant reload <nome>` |
| `provision.sh` precisa rodar de novo | Script alterado depois da criação da VM | `vagrant provision <nome>` |
| Sincronização de arquivos falha | `rsync` ausente no host | `sudo apt install rsync` |

## Segurança

Este ambiente é **somente para estudo e testes locais**:

- as VMs usam o usuário e a senha padrão `vagrant`;
- o `registry` do laboratório é acessado sem TLS (`insecure-registries`) nos capítulos de registry;
- o grupo `docker` equivale a acesso root no host.

Não reutilize essas configurações em produção. Também **não versione segredos** (senhas, tokens, chaves privadas, `.env`): o `.gitignore` já exclui a pasta `file/` e as chaves `key` e `key.pub` geradas no laboratório.

## Roadmap do manual

O material de cada módulo está na pasta [`recursos/`](recursos/), em Markdown. As imagens ficam em [`imagens/`](imagens/).

| Módulo | Tema | Status | Material |
| ------ | ---- | ------ | -------- |
| 01 | Instalação, arquitetura e fundamentos | Concluído | [Capítulo 01](recursos/capitulo-01-fundamentos-e-instalacao.md) |
| 02 | Comandos estruturais e ciclo de vida | Concluído | - |
| 03 | Docker Images: melhores práticas e multistage build | Em breve | — |
| 04 | Persistência de dados com volumes | Em breve | — |
| 05 | Plugins de volumes e armazenamento distribuído | Em breve | — |
| 06 | Engenharia de redes no Docker | Em breve | — |
| 07 | Orquestração local com Docker Compose | Em breve | — |
| 08 | Algoritmo de consenso Raft e introdução ao Docker Swarm | Em breve | — |
| 09 | Docker Swarm: registros, services e tasks | Em breve | — |
| 10 | Docker Swarm: gestão avançada de stacks | Em breve | — |
| 11 | Monitorização avançada (Prometheus, Node Exporter, Grafana e cAdvisor) | Em breve | — |
| 12 | Ferramentas de ecossistema (Swarmpit, Portainer, Harbor e outras) | Em breve | — |
| 13 | Transição e fundamentos de Kubernetes | Em breve | — |
| 14 | Projeto final profissional com Docker e Kubernetes | Em breve | — |

## Contribuindo

Correções e sugestões são bem-vindas. Abra uma *issue* descrevendo o problema (inclua o sistema do host, a versão do Vagrant e a saída do erro) ou envie um *pull request* com uma alteração objetiva por vez.

## Licença

Distribuído sob a **licença MIT**. Consulte o arquivo [`LICENSE`](LICENSE) para o texto completo.

## Referências

- Docker Engine: <https://docs.docker.com/engine/install/>
- Vagrant: <https://developer.hashicorp.com/vagrant>
- Catálogo de boxes: <https://portal.cloud.hashicorp.com/vagrant/discover>
- vagrant-libvirt: <https://github.com/vagrant-libvirt/vagrant-libvirt>
- Certificação DCA (Mirantis): <https://training.mirantis.com/certification/dca-certification-exam/>
