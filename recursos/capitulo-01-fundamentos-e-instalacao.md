# Capítulo 01 - Fundamentos e Instalação

> **Manual Docker: do zero à certificação DCA e ao projeto final com Docker e Kubernetes**

## Objetivos do capítulo

Ao final deste capítulo você será capaz de:

- Explicar o que é virtualização e diferenciar hipervisores Tipo 1 e Tipo 2;
- Explicar o que são containers e por que eles **não** são máquinas virtuais;
- Descrever a arquitetura do Docker (cliente, daemon, containerd, runc, registry);
- Montar o laboratório do curso com **KVM + libvirt + Vagrant**;
- Instalar o **Docker Engine** em Debian e AlmaLinux (RHEL-like);
- Validar a instalação e interpretar a saída de `docker version` e `docker info`.

---

## Como este manual está organizado

Este manual segue o programa da certificação **Docker Certified Associate (DCA)**, hoje administrada pela **Mirantis**, e termina com um projeto profissional usando Docker e Kubernetes.

### A prova DCA em resumo

A prova tem **55 questões** (13 de múltipla escolha e 42 de múltipla escolha com opções discretas, as chamadas *DOMC*), com duração de **90 minutos**. O conteúdo é dividido em seis domínios:

| Domínio | Peso |
| ------- | ---- |
| Orquestração (Swarm e Kubernetes) | 25% |
| Criação, gerenciamento e registry de imagens | 20% |
| Instalação e configuração | 15% |
| Redes (networking) | 15% |
| Segurança | 15% |
| Armazenamento e volumes | 10% |

> **Importante:** valores, preço e regras de renovação mudam com o tempo. Confirme sempre no site oficial da Mirantis (training.mirantis.com) antes de agendar o exame. Os nomes dos produtos também mudaram: o antigo *Docker Enterprise / UCP* hoje se chama *Mirantis Kubernetes Engine (MKE)*.

### Índice do Conteúdo Oficial

Este manual foi estruturado com base nos requisitos oficiais da certificação Docker Certified Associate (DCA). Ao longo do nosso percurso, iremos abordar os seguintes módulos práticos:

- 📦 **Docker-DCA 01: Instalação, Arquitetura e Fundamentos**
- 🖥️ **Docker-DCA 02: Comandos Estruturais, Ciclo de Vida**
- 🛠️ **Docker-DCA 03: Docker Images – Melhores Práticas e Multistage Build**
- 💾 **Docker-DCA 04: Persistência de Dados com Volumes**
- 🔌 **Docker-DCA 05: Plugins de Volumes e Armazenamento Distribuído**
- 🌐 **Docker-DCA 06: Engenharia de Redes no Docker (Networking)**
- 🎼 **Docker-DCA 07: Orquestração Local com Docker Compose (docker-compose)**
- 🤝 **Docker-DCA 08: Algoritmo de Consenso Raft e Introdução ao Docker Swarm**
- 🚀 **Docker-DCA 09: Docker Swarm – Registos, Services e Tasks**
- 🗺️ **Docker-DCA 10: Docker Swarm – Gestão Avançada de Stacks**
- 📊 **Docker-DCA 11: Monitorização Avançada (Prometheus + Node Exporter + Grafana + cAdvisor)**
- 🧰 **Docker-DCA 12: Ferramentas de Ecossistema (PWD, Swarmpit, Portainer, Harbor e Docker Machine)**
- ☸️ **Docker-DCA 13: Transição e Fundamentos de Kubernetes**
- 🏁 **Docker-DCA 14: Projeto Final Profissional com Docker e Kubernetes**
---

# Parte 1 - Virtualização

## O que é virtualização

A virtualização é uma tecnologia que permite a um único computador físico **(host)** executar múltiplas máquinas virtuais **(VMs)**, cada uma com seu próprio sistema operacional **(guest)**.

Essas VMs compartilham os recursos físicos (CPU, memória, disco e rede) do host, funcionando como sistemas independentes dentro de um ambiente isolado. Em outras palavras, a virtualização torna possível executar **sistemas operacionais dentro de sistemas operacionais**. Cada máquina virtual roda como um processo no sistema host, gerenciado pelo hipervisor.

> **Observação:** O **Host** é o computador físico real: a máquina que você pode tocar, com processador (CPU), memória RAM e disco instalados. A **VM** é um "computador de software": ela se comporta como um computador real, com seu próprio sistema operacional e aplicativos, mas não existe fisicamente; é apenas um conjunto de arquivos e um processo rodando no host. O **Guest** é o sistema operacional que roda dentro da VM (como um Windows rodando dentro de um Linux, ou vice-versa).

**Vantagens da virtualização:**

- Permite testar e validar configurações de software de forma segura e reversível;
- Facilita o ensino e o aprendizado de administração de sistemas;
- Possibilita executar softwares legados em sistemas modernos;
- Aumenta a eficiência e o aproveitamento do hardware.

No Linux, a virtualização tem papel estratégico: o suporte está integrado ao próprio kernel. O **KVM (Kernel-based Virtual Machine)** transforma o kernel Linux em um hipervisor, permitindo executar VMs com desempenho próximo ao do hardware real.

## Abordagens de virtualização

Existem três abordagens principais.

### Virtualização completa (Full Virtualization)

O hipervisor apresenta à VM um hardware virtual completo, de modo que o sistema convidado roda **sem nenhuma modificação** e não precisa saber que está virtualizado. Hoje isso é feito com **assistência de hardware** (Intel VT-x e AMD-V), que permite à CPU executar o código do guest diretamente, com baixo overhead.

> **Exemplos:** `KVM`, `VMware ESXi`, `Microsoft Hyper-V`, `Xen (modo HVM)`, `VirtualBox` e `VMware Workstation` (estes dois também usam assistência de hardware).

### Paravirtualização

Na paravirtualização (PV), o sistema convidado **sabe** que está rodando sobre um hipervisor e é modificado para colaborar com ele. As instruções privilegiadas do guest são substituídas por **hypercalls**.

- **Hypercalls:** são chamadas diretas ao hipervisor. Em vez de a VM tentar "tomar o controle" do hardware, ela pede ao hipervisor: "execute esta escrita em disco para mim".

Na prática atual, a paravirtualização aparece sobretudo como **drivers paravirtualizados** dentro de VMs de virtualização completa (por exemplo, os drivers `virtio` no KVM), que aceleram disco e rede.

> **Exemplos:** `Xen (modo PV)`, drivers `virtio` (KVM).

### Emulação (virtualização por software)

Na emulação, o software simula **cada componente** de um computador físico, inclusive a CPU, traduzindo instruções de uma arquitetura para outra (tradução binária). É o método mais versátil (permite, por exemplo, rodar um sistema ARM em um PC x86) e também o **mais lento**.

> **Exemplo:** `QEMU` em modo puro (sem aceleração KVM).

> **Observação:** o QEMU é usado em dois modos. Sozinho, ele **emula** o hardware. Combinado com o KVM, ele cuida apenas da parte de dispositivos e a CPU passa a rodar com aceleração de hardware. É assim que o nosso laboratório funciona.

## Por que utilizar a virtualização

- **Melhor aproveitamento de recursos:** vários servidores compartilham o mesmo hardware físico.
- **Redução de custos operacionais:** menor consumo de energia, refrigeração e espaço físico.
- **Facilidade de manutenção:** snapshots, clonagem e migração reduzem o tempo de recuperação.
- **Isolamento e segurança:** falhas em uma VM não afetam as demais.
- **Flexibilidade e escalabilidade:** criação rápida de novos servidores.

## Tipos de virtualização

Além da virtualização de servidores, é possível virtualizar outros elementos da infraestrutura de TI:

- Área de trabalho
- Rede
- Armazenamento
- Dados
- Aplicativos
- Data center
- CPU e GPU
- Nuvem (cloud)

## O que é um hipervisor

O hipervisor é o componente que gerencia a execução das máquinas virtuais, controlando o acesso delas aos recursos físicos do host e mantendo o isolamento entre elas.

**Responsabilidades:**

- Gerenciar o hardware físico (CPU, RAM, disco, rede);
- Distribuir recursos entre as máquinas virtuais;
- Garantir o isolamento entre elas;
- Criar, executar, pausar, migrar e remover VMs.

### Hipervisor Tipo 1 (bare metal)

Executa **diretamente sobre o hardware**, sem sistema operacional convencional por baixo. Por isso também é chamado de *bare metal* ou *nativo*. É altamente eficiente e tem superfície de ataque menor, mas normalmente exige uma máquina separada para gerenciá-lo.

> **Exemplos:** `VMware ESXi`, `Microsoft Hyper-V`, `Xen`, `Proxmox VE` (que usa KVM).

![Hypervisor-tipo1](../imagens/hypervisor1.png)

> **E o KVM?** O KVM é um módulo do kernel Linux. Como o kernel passa a atuar como hipervisor rodando direto no hardware, o KVM é classificado como Tipo 1, embora você o utilize a partir de um sistema Linux completo.

### Hipervisor Tipo 2 (hospedado)

Executa **como uma aplicação dentro de um sistema operacional** já instalado. É comum em desktops e notebooks de engenheiros, analistas de segurança e estudantes. Costuma oferecer ferramentas extras para o guest (copiar e colar, pastas compartilhadas), mas acessa o hardware por meio do SO host, o que introduz latência. Se o host for comprometido, todos os guests também ficam expostos.

> **Exemplos:** `Oracle VirtualBox`, `VMware Workstation Pro`, `VMware Fusion`, `Parallels Desktop`.

![Hypervisor-tipo2](../imagens/hypervisor2.png)

### Hipervisores no mercado

| Solução | Tipo | Observação |
| ------- | ---- | ---------- |
| VMware ESXi | 1 | Virtualização de servidores em data center |
| Microsoft Hyper-V | 1 | Integrado ao Windows Server e ao Windows Pro |
| Xen / Citrix Hypervisor | 1 | Código aberto (Xen), versão comercial (Citrix) |
| Linux KVM | 1 | Nativo do kernel Linux; base do Proxmox, oVirt e OpenStack |
| VMware Workstation Pro / Fusion Pro | 2 | Desktop (Windows, Linux e macOS) |
| Oracle VirtualBox | 2 | Código aberto; Linux, macOS e Windows |
| Parallels Desktop | 2 | Voltado ao macOS |
| Red Hat OpenShift Virtualization | n/a | Baseado no KubeVirt: VMs gerenciadas pelo Kubernetes |

## Máquinas virtuais (VMs)

Uma VM normalmente é composta por vários arquivos: a configuração, o disco virtual e, opcionalmente, *snapshots* que preservam o estado em determinado momento. Ela se comporta como um computador real, com BIOS/UEFI, controladores, disco, interfaces de rede e drivers próprios.

## Recuperação de desastres e alta disponibilidade

Em caso de falha grave, é possível restaurar uma VM a partir de um snapshot ou migrá-la para outro host. Como cada VM é independente, a falha de uma não afeta as demais. A virtualização é, junto com os containers, um dos pilares da computação em nuvem.

---

# Parte 2 - KVM, libvirt e ferramentas de gerenciamento

## KVM - Kernel-based Virtual Machine

O **KVM** é a solução nativa de virtualização completa do Linux, integrada ao kernel desde a versão `2.6.20`. Ele permite executar múltiplos sistemas operacionais simultaneamente (Linux, Windows, BSD) e usa o **QEMU** como mecanismo de emulação de dispositivos.

### Principais recursos

- **Overcommitting:** permite alocar mais CPU/RAM virtuais do que o disponível fisicamente.
- **KSM (Kernel Same-page Merging):** VMs compartilham páginas de memória idênticas, reduzindo o consumo de RAM.
- **QEMU Guest Agent:** agente instalado no guest para controle e monitoramento pelo host.
- **Compatibilidade com Hyper-V:** implementa funções do Hyper-V que otimizam VMs Windows.

### Ferramentas de gerenciamento

A camada de gerenciamento da virtualização no Linux é a **libvirt**, que oferece uma API unificada e independente de hipervisor.

- **virsh:** CLI da libvirt. Cria, inicia, pausa, lista e encerra VMs (domínios). Instalada com o pacote `libvirt-clients`.
- **virt-manager:** interface gráfica leve para gerenciar VMs localmente.
- **virt-install:** utilitário de linha de comando para provisionar VMs.
- **Cockpit:** console web que permite gerenciar VMs pelo navegador.
- **KubeVirt:** gerencia VMs dentro do Kubernetes; base do OpenShift Virtualization.

### KVM vs. VMware vs. Hyper-V

| Critério | KVM | VMware (ESXi/vSphere) | Hyper-V |
| -------- | --- | --------------------- | ------- |
| Licença | Código aberto, sem custo de licença do hipervisor | Comercial | Incluído no Windows Server (conforme licenciamento) |
| Ecossistema | Linux, comunidade open source | Maduro, ferramentas avançadas de gestão | Integrado ao mundo Microsoft |
| Guests suportados | Linux, Windows, BSD | Muito amplo | Windows e Linux |
| Melhor cenário | Custo baixo e flexibilidade | Grandes empresas com necessidades complexas | Organizações investidas em Microsoft |

Na hora de escolher uma plataforma, avalie custo, recursos (live migration, armazenamento, alta disponibilidade), desempenho para a sua carga de trabalho, maturidade do ecossistema e integração com a infraestrutura existente.

---

# Parte 3 - Containers

Até aqui falamos de máquinas virtuais. O Docker trabalha com outra ideia: **containers**.

## O que é um container

Um container é um **processo (ou grupo de processos) isolado** que roda no kernel do próprio host. Ele não carrega um sistema operacional completo nem um kernel próprio: carrega apenas a aplicação e suas dependências (bibliotecas, binários, arquivos de configuração).

O isolamento é feito por recursos do próprio kernel Linux:

| Recurso do kernel | Função |
| ----------------- | ------ |
| **Namespaces** | Isolam o que o processo *enxerga*: PIDs (`pid`), rede (`net`), pontos de montagem (`mnt`), hostname (`uts`), comunicação entre processos (`ipc`) e usuários (`user`) |
| **cgroups** (control groups) | Limitam e medem o que o processo *consome*: CPU, memória, I/O de disco, número de processos |
| **Union filesystem** (ex.: `overlay2`) | Empilha camadas de arquivos somente leitura e uma camada gravável por container |
| **Capabilities e seccomp** | Restringem o que o processo pode *fazer* (segurança, Capítulo 09) |

> **Resumo:** container = processo Linux + namespaces + cgroups + sistema de arquivos em camadas.

## Containers vs. máquinas virtuais

| Característica | Máquina virtual | Container |
| -------------- | --------------- | --------- |
| Kernel | Cada VM tem o seu | Compartilha o kernel do host |
| Tamanho típico | Gigabytes | Megabytes |
| Tempo de inicialização | Segundos a minutos | Frações de segundo a poucos segundos |
| Isolamento | Forte (hardware virtualizado) | Menor (kernel compartilhado) |
| Densidade por host | Dezenas | Centenas ou milhares |
| Portabilidade | Imagem de disco grande | Imagem em camadas, leve e versionada |
| Sistema convidado | Qualquer SO | Mesmo tipo de kernel do host (containers Linux exigem kernel Linux) |

![VM vs Container](../imagens/container-vm.png)


> **Atenção para a prova:** containers **não** substituem VMs em todos os cenários. Como compartilham o kernel, o isolamento é menor. Na prática, containers e VMs são usados juntos: neste laboratório, os containers rodarão **dentro** de VMs.

## Um pouco de história

- **1979 - 2000:** `chroot` e, depois, FreeBSD Jails e Solaris Zones abrem caminho para o isolamento de processos.
- **2008:** o Linux ganha namespaces e cgroups completos; surge o **LXC**.
- **2013:** a empresa dotCloud apresenta o **Docker**, que torna containers simples de usar com imagens, `Dockerfile` e um registry público.
- **2015:** criação da **Open Container Initiative (OCI)**, que padroniza o formato de imagem e o runtime.
- **Hoje:** o Docker usa o **containerd** e o **runc** (ambos padronizados pela OCI), e o Kubernetes também executa containers com runtimes compatíveis com a OCI.

## Arquitetura do Docker

O Docker segue um modelo **cliente-servidor**:

```
 ┌────────────┐   API REST    ┌──────────┐        ┌────────────┐      ┌──────┐
 │ docker CLI │ ────────────► │  dockerd │ ─────► │ containerd │ ───► │ runc │ ──►     container
 └────────────┘ (docker.sock) └──────────┘        └────────────┘      └──────┘
                                    │
                                    ▼
                             Registry (Docker Hub, privado)
```

| Componente | Função |
| ---------- | ------ |
| **Docker CLI** (`docker`) | Cliente de linha de comando. Converte os comandos em chamadas à API REST. |
| **Docker daemon** (`dockerd`) | Serviço que escuta a API e gerencia imagens, containers, redes e volumes. |
| **containerd** | Runtime de alto nível: gerencia o ciclo de vida do container e o armazenamento de imagens. |
| **runc** | Runtime de baixo nível, padrão OCI: efetivamente cria o container usando namespaces e cgroups. |
| **Registry** | Repositório de imagens (Docker Hub, registry privado). |

### Comunicação entre cliente e daemon

- Por padrão, o CLI conversa com o daemon pelo **socket Unix** `/var/run/docker.sock`.
- O daemon pode ser exposto por TCP: porta **2375** (sem criptografia, **não recomendado**) ou **2376** (com TLS).
- Quem tem acesso ao socket ou à porta do daemon tem, na prática, **acesso de root ao host**. Veremos como proteger isso no Capítulo 09.

### Objetos do Docker

| Objeto | Descrição |
| ------ | --------- |
| **Imagem** | Modelo somente leitura, em camadas, usado para criar containers. |
| **Container** | Instância em execução (ou parada) de uma imagem. |
| **Volume** | Armazenamento persistente gerenciado pelo Docker. |
| **Rede** | Canal de comunicação entre containers e com o mundo externo. |
| **Service / Stack** | Objetos de orquestração do Docker Swarm (Capítulo 08). |

## Edições e produtos

| Produto | Descrição |
| ------- | --------- |
| **Docker Engine (CE)** | Motor de código aberto (licença Apache 2.0), instalado no Linux. **É o que usaremos.** |
| **Docker Desktop** | Aplicativo para Windows, macOS e Linux, com interface gráfica e VM integrada. Possui regras de licenciamento para empresas de grande porte. |
| **Mirantis Container Runtime (MCR)** | Antigo *Docker Enterprise Engine*, versão comercial com suporte. |
| **Mirantis Kubernetes Engine (MKE)** e **Mirantis Secure Registry (MSR)** | Antigos *UCP* e *DTR*, plataformas de orquestração e registry corporativo. |

> **Dica DCA:** a prova foi criada para o ecossistema Enterprise, mas a maior parte do conteúdo vale para o Docker Engine (CE). Estude com o Engine e conheça os nomes dos produtos Mirantis.

---

# Parte 4 - Preparando o laboratório

Vamos instalar o Docker em máquinas virtuais, usando **Vagrant** com **libvirt/KVM** e o **virt-manager** como interface gráfica. Você pode usar outra solução de virtualização, mas recomendo seguir exatamente o que está listado aqui para evitar diferenças.

> Lembre-se de habilitar a virtualização **Intel VT-x** ou **AMD-V (SVM)** na UEFI/BIOS.

## Topologia do laboratório

| VM | Sistema | vCPU | RAM | IP | Função |
| -- | ------- | ---- | --- | -- | ------ |
| `master` | Debian 12 | 2 | 2 GB | 192.168.200.10 | Manager do Swarm / nó de controle |
| `node01` | Debian 12 | 2 | 2 GB | 192.168.200.21 | Worker |
| `node02` | AlmaLinux 8 | 1 | 1 GB | 192.168.200.22 | Worker (família RHEL) |
| `registry` | Debian 12 | 2 | 2 GB | 192.168.200.50 | Registry privado |

Neste capítulo subiremos apenas `node01` (Debian) e `node02` (AlmaLinux), para praticar a instalação do Docker nas duas famílias de distribuição. As demais VMs serão usadas nos próximos capítulos.

**Requisitos mínimos do computador host:** CPU com virtualização por hardware, 8 GB de RAM (16 GB recomendado), 40 GB livres em disco e acesso à internet.

> **Nota:** as boxes usadas são Debian 12 (`bookworm`). Nos capítulos seguintes você pode migrar para Debian 13 sem problemas, pois ambos são suportados pelo Docker Engine.

## O que é o Vagrant

O Vagrant é um software de código aberto para criar e manter ambientes virtuais portáteis, usando VirtualBox, KVM, Hyper-V, VMware, containers Docker e até a AWS como *providers*. Ele descreve a infraestrutura em um arquivo de texto (o `Vagrantfile`), o que torna o laboratório **reproduzível**: qualquer pessoa executa `vagrant up` e obtém o mesmo ambiente.

## Instalando o KVM e o virt-manager (Debian/Ubuntu)

### 1. Verifique o suporte à virtualização

```bash
paulo@ubuntu:~$ grep -E --color '(vmx|svm)' /proc/cpuinfo
flags		: fpu vme de pse tsc msr pae mce cx8 apic sep mtrr pge mca cmov pat pse36 clflush mmx fxsr sse sse2 ss syscall nx pdpe1gb rdtscp lm arch_perfmon rep_good nopl xtopology cpuid tsc_known_freq pni pclmulqdq vmx ssse3 fma cx16 pdcm pcid sse4_1 sse4_2 x2apic movbe popcnt tsc_deadline_timer aes xsave avx f16c rdrand hypervisor lahf_lm abm 3dnowprefetch cpuid_fault pti ssbd ibrs ibpb stibp tpr_shadow flexpriority ept vpid ept_ad fsgsbase tsc_adjust sgx bmi1 avx2 smep bmi2 erms invpcid mpx rdseed adx smap clflushopt xsaveopt xsavec xgetbv1 xsaves arat vnmi umip md_clear flush_l1d arch_capabilities
vmx flags	: vnmi preemption_timer invvpid ept_x_only ept_ad ept_1gb flexpriority tsc_offset vtpr mtf vapic ept vpid unrestricted_guest shadow_vmcs pml
flags
```

Se o comando retornar `vmx` (Intel VT-x) ou `svm` (AMD-V), a CPU suporta virtualização por hardware. Para uma checagem mais completa, instale o pacote `cpu-checker` e rode `kvm-ok`.

> **Boa prática:** confirme também que a virtualização está ativada na BIOS/UEFI. Sem isso, o KVM não inicia mesmo que a CPU ofereça suporte.

### 2. Atualize o sistema

![Atualização](../imagens/atualizacao.png)

> **Dica:** após uma atualização completa, reinicie (`sudo reboot`) para carregar o kernel e os módulos novos.

### 3. Instale os pacotes

```bash
paulo@ubuntu:~$ sudo apt install qemu-system-x86 libvirt-daemon-system libvirt-clients libvirt-daemon virtinst bridge-utils libosinfo-bin libguestfs-tools virt-manager
Installing:                     
  bridge-utils      libvirt-clients        qemu-system-x86
  libguestfs-tools  libvirt-daemon         virt-manager
  libosinfo-bin     libvirt-daemon-system  virtinst
```

A instalação ocupa apenas uns, `78.4 MB` do sistema.

![Instalação-kvm](../imagens/instalacao-kvm.png)

| Pacote | Função |
| ------ | ------ |
| `qemu-system-x86` | Emulador/virtualizador QEMU; com o KVM, usa aceleração por hardware (VT-x / AMD-V). |
| `libvirt-daemon-system` | Daemon `libvirtd` e configurações padrão para gerenciar o KVM/QEMU. |
| `libvirt-clients` | Ferramentas de linha de comando, como `virsh`. |
| `libvirt-daemon` | Daemon que faz a ponte entre a libvirt e o hipervisor; coordena redes e storage pools. |
| `virtinst` | Ferramentas como `virt-install` e `virt-clone`. |
| `bridge-utils` | Criação de bridges de rede. |
| `libosinfo-bin` | Base de dados de sistemas operacionais (`osinfo-query`). |
| `libguestfs-tools` | Edição de discos de VMs sem iniciá-las (`guestmount`, `virt-edit`). |
| `virt-manager` | Interface gráfica para gerenciar VMs, redes, discos, CPU e RAM. |


Podemos ver que a instalação terminou com êxito:

```bash
update-initramfs: Generating /boot/initrd.img-7.0.0-44-generic
Processing triggers for install-info (7.2-5ubuntu2)…
Processing triggers for desktop-file-utils (0.28-1build1)…
Processing triggers for hicolor-icon-theme (0.18-2build1)…
Processing triggers for gnome-menus (3.38.1-1ubuntu1)…
Processing triggers for libc-bin (2.43-2ubuntu2.7)…
Processing triggers for libvirt-daemon (12.0.0-1ubuntu5.7)…
```

### 4. Permissões e serviço

Adicione seu usuário aos grupos `libvirt` e `kvm` para não precisar de senha de root a cada operação:

```bash
paulo@ubuntu:~$ sudo usermod -aG libvirt,kvm paulo
[sudo: authenticate] Password:         
paulo@ubuntu:~$ id paulo 
uid=1000(paulo) gid=1000(paulo) groups=1000(paulo),4(adm),24(cdrom),27(sudo),30(dip),46(plugdev),100(users),991(kvm),111(lpadmin),114(lxd),973(libvirt)
```
- id ---> confere os grupos do usuário paulo.

Habilite e inicie o serviço:

```bash
paulo@ubuntu:~$ sudo systemctl enable --now libvirtd
Synchronizing state of libvirtd.service with SysV service script with /usr/lib/systemd/systemd-sysv-install.
Executing: /usr/lib/systemd/systemd-sysv-install enable libvirtd
```

Confira o estado do serviço.

```bash
paulo@ubuntu:~$ sudo systemctl status libvirtd
● libvirtd.service - libvirt legacy monolithic daemon
     Loaded: loaded (/usr/lib/systemd/system/libvirtd.service; enabled; preset:>
     Active: active (running) since Tue 2026-12-01 14:39:03 WAT; 52s ago
 Invocation: f858c2043c67407cb8e3ec0d233a3315
TriggeredBy: ● libvirtd-ro.socket
             ● libvirtd-admin.socket
             ● libvirtd.socket
       Docs: man:libvirtd(8)
             https://libvirt.org/
   Main PID: 21213 (libvirtd)
      Tasks: 23 (limit: 32768)
     Memory: 8M (peak: 9M)
        CPU: 1.157s
     CGroup: /system.slice/libvirtd.service
             ├─21213 /usr/sbin/libvirtd --timeout 120
             ├─21310 /usr/sbin/dnsmasq --conf-file=/var/lib/libvirt/dnsmasq/def>
             └─21311 /usr/sbin/dnsmasq --conf-file=/var/lib/libvirt/dnsmasq/def>

Dec 01 14:39:03 ubuntu systemd[1]: Started libvirtd.service - libvirt legacy mo>
Dec 01 14:39:04 ubuntu dnsmasq[21310]: started, version 2.92 cachesize 150
Dec 01 14:39:04 ubuntu dnsmasq[21310]: compile time options: IPv6 GNU-getopt DB>
lines 1-21
```

Depois, **encerre a sessão e entre novamente** para que os grupos sejam aplicados.

> **Observação:** se o `virt-manager` mostrar o erro `default network is not active`, inicie a rede padrão com `virsh net-start default` e, para que suba junto com o sistema, use `virsh net-autostart default`.

> **Nota de segurança:** em produção, não conceda permissões administrativas amplas sem necessidade. Neste material mantemos o uso de `sudo` para simplificar.

### 5. Pacotes adicionais para o Vagrant

```bash
paulo@ubuntu:~$ sudo apt install libvirt-dev nfs-kernel-server rsync build-essential
rsync is already the newest version (3.5.2+ds1-2ubuntu0.26.04.1).
rsync set to manually installed.
Installing:                 
  build-essential  libvirt-dev  nfs-kernel-server

Installing dependencies:
  dpkg-dev                 libalgorithm-diff-xs-perl  liblsan0
  fakeroot                 libalgorithm-merge-perl    libpkgconf7
  g++                      libasan8                   libquadmath0
  g++-15                   libcc1-0                   libstdc++-15-dev
  g++-15-x86-64-linux-gnu  libcrypt-dev               libtsan2
  g++-x86-64-linux-gnu     libdpkg-perl               libubsan1
  gcc                      libevent-core-2.1-7t64     lto-disabled-list
  gcc-15                   libfakeroot                make
  gcc-15-x86-64-linux-gnu  libfile-fcntllock-perl     nfs-common
  gcc-x86-64-linux-gnu     libgcc-15-dev              pkgconf
  keyutils                 libhwasan0                 pkgconf-bin
  libalgorithm-diff-perl   libitm1                    rpcbind
```

O `build-essential` é um meta-pacote do Debian/Ubuntu que instala as ferramentas básicas de compilação (`gcc`, `g++`, `make`, `libc6-dev`, `dpkg-dev`). Ele é necessário porque o plugin `vagrant-libvirt` compila extensões Ruby durante a instalação.

| Pacote | Descrição |
| ------ | --------- |
| `gcc` / `g++` | Compiladores C e C++ |
| `make` | Automatiza a compilação |
| `libc6-dev` | Headers da biblioteca C |
| `dpkg-dev` | Ferramentas para criar pacotes Debian |

![Build-install](../imagens/build-install.png)

## Instalando o Vagrant

A instalação do vagrant pode ser encotrada [aqui](https://developer.hashicorp.com/vagrant/install).

### Debian/Ubuntu (repositório da HashiCorp)

```bash
# 1. Chave GPG
paulo@ubuntu:~$ wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
--2026-12-01 14:50:23--  https://apt.releases.hashicorp.com/gpg
Resolving apt.releases.hashicorp.com (apt.releases.hashicorp.com)... 3.174.129.43, 3.174.129.49, 3.174.129.114, ...
Connecting to apt.releases.hashicorp.com (apt.releases.hashicorp.com)|3.174.129.43|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 1725 (1.7K) [application/x-www-form-urlencoded]
Saving to: ‘STDOUT’

-                   100%[===================>]   1.68K  --.-KB/s    in 0s      

2026-12-01 14:50:24 (19.9 MB/s) - written to stdout [1725/1725]

# 2. Repositório
paulo@ubuntu:~$ echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
[sudo: authenticate] Password:         
deb [arch=amd64 signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com resolute main

# 3. Atualize
paulo@ubuntu:~$ sudo apt update 
Get:1 https://apt.releases.hashicorp.com resolute InRelease [12.9 kB]          
Get:2 https://apt.releases.hashicorp.com resolute/main amd64 Packages [338 kB] 
Get:3 http://security.ubuntu.com/ubuntu resolute-security InRelease [137 kB]   
Hit:4 http://ao.archive.ubuntu.com/ubuntu resolute InRelease                   
Get:5 http://security.ubuntu.com/ubuntu resolute-security/main amd64 Packages [767 kB]
Hit:6 http://ao.archive.ubuntu.com/ubuntu resolute-updates InRelease           
Hit:7 http://ao.archive.ubuntu.com/ubuntu resolute-backports InRelease         
Fetched 918 kB in 17s (54.8 kB/s)                                              
2 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

> Ao rodar `apt update`, procure a linha com `apt.releases.hashicorp.com`. Se ela aparece, o repositório foi adicionado corretamente.

Instalação

```bash
paulo@ubuntu:~$ sudo apt install vagrant
Installing:                     
  vagrant

Summary:
  Upgrading: 0, Installing: 1, Removing: 0, Not Upgrading: 2
  Download size: 90.6 MB
  Space needed: 274 MB / 488 GB available
...

debconf: falling back to frontend: Readline
Selecting previously unselected package vagrant.
(Reading database… 161810 files and directories currently installed.)
Preparing to unpack …/vagrant_2.4.9-1_amd64.deb…
Unpacking vagrant (2.4.9-1)…
Setting up vagrant (2.4.9-1)… 
```

### Verifique a instalação

```bash
paulo@ubuntu:~$ vagrant --version
Vagrant 2.4.9
```

### Para Windows

Baixe o instalador em <https://developer.hashicorp.com/vagrant/install>, execute-o e avance até o final.

### Outras distribuições Linux

Em sistemas Debian-like use `sudo dpkg -i <pacote>.deb`; em sistemas RHEL-like use `sudo rpm -i <pacote>.rpm` (ou o repositório da HashiCorp com `dnf`).

> Para mais detalhes sobre o Vagrant, veja o [vídeo](https://www.youtube.com/watch?v=yW-2dFpL2-k) e o post de Caio Delgado: <https://caiodelgado.dev/vagrant-101>.

### Instale o plugin do libvirt

```bash
paulo@ubuntu:~$ vagrant plugin install vagrant-libvirt
Installing the 'vagrant-libvirt' plugin. This can take a few minutes...
Fetching xml-simple-1.1.9.gem
Fetching racc-1.8.1.gem
Building native extensions. This could take a while...
Fetching nokogiri-1.19.7-x86_64-linux-gnu.gem
Fetching ruby-libvirt-0.8.4.gem
Building native extensions. This could take a while...
Fetching formatador-1.2.3.gem
Fetching fog-core-2.6.0.gem
Fetching fog-xml-0.1.5.gem
Fetching fog-json-1.3.0.gem
Fetching fog-libvirt-0.16.0.gem
Fetching diffy-3.4.4.gem
Fetching vagrant-libvirt-0.12.2.gem
Installed the plugin 'vagrant-libvirt (0.12.2)'!
```

> Repare que o plugin é instalado **sem privilégios administrativos**, pois fica no diretório do usuário (`~/.vagrant.d`).

### Abra o virt-manager

O virt-magaer pode ser chamado pelo terminal ou pela interface grafica.

```bash
virt-manager
```
![virt-manager](../imagens/virt-manager.png)

> **Dica:** em **Ajuda → Sobre** você confere a versão instalada, útil para checar compatibilidade com a libvirt e o QEMU.

![virt-manager](../imagens/virt-manager-sobre.png)

---

# Parte 5 - O ambiente do laboratório

Crie um diretório para o projeto e entre nele:

```bash
paulo@ubuntu:~$ mkdir -p Documents/docker-lab/{file,imagens,recursos}
paulo@ubuntu:~$ cd Documents/
paulo@ubuntu:~/Documents$ ls -l docker-lab/
total 12
drwxrwxr-x 2 paulo paulo 4096 Dec  1 15:34 file
drwxrwxr-x 2 paulo paulo 4096 Dec  1 15:34 imagens
drwxrwxr-x 2 paulo paulo 4096 Dec  1 15:34 recursos
```

![Ambiente](../imagens/ambiente-docker.png)

## O que é o Vagrantfile

A função do `Vagrantfile` é descrever **quais máquinas o projeto precisa e como configurá-las e provisioná-las**. Ele deve ficar no controle de versão (Git) junto com o projeto, para que outras pessoas executem `vagrant up` e tenham o mesmo ambiente. A sintaxe é **Ruby**, mas você não precisa saber Ruby: quase tudo são atribuições simples de variáveis.

### Vagrantfile do laboratório

Crie o arquivo `Vagrantfile`:

Use um editor ao seu gosto.

```ruby
# -*- mode: ruby -*-
# vi: set ft=ruby :

domain = "docker-lab.example"
network_ip_range = "192.168.200"

machines = {
  "master"   => {"memory" => "2048", "cpu" => "2", "ip" => "10", "image" => "debian/bookworm64"},
  "node01"   => {"memory" => "2048", "cpu" => "2", "ip" => "21", "image" => "debian/bookworm64"},
  "node02"   => {"memory" => "1024", "cpu" => "1", "ip" => "22", "image" => "almalinux/8"},
  "registry" => {"memory" => "2048", "cpu" => "2", "ip" => "50", "image" => "debian/bookworm64"}
}

Vagrant.configure("2") do |config|
  config.vm.boot_timeout = 600

  config.vm.provider "libvirt" do |libvirt|
    libvirt.uri = "qemu:///system"
  end

  machines.each do |name, conf|
    config.vm.define name do |machine|
      machine.vm.box = conf["image"]
      machine.vm.hostname = "#{name}.#{domain}"

      machine.vm.network "private_network",
        ip: "#{network_ip_range}.#{conf["ip"]}",
        libvirt__network_name: "vagrant-private-net"

      machine.vm.provider "libvirt" do |libvirt|
        libvirt.memory = conf["memory"]
        libvirt.cpus = conf["cpu"]
      end

      # Passa variáveis de ambiente para o script de provisionamento
      machine.vm.provision "shell",
        path: "provision.sh",
        env: {"REGISTRY_IP" => "#{network_ip_range}.50"}
    end
  end
end
```

### O script provision.sh

O `provision.sh` é executado dentro de cada VM no primeiro `vagrant up` (ou com `vagrant provision`) e automatiza a configuração inicial. Neste capítulo ele apenas configura a resolução de nomes e instala utilitários básicos. **A instalação do Docker será feita manualmente**, para que você aprenda cada passo (a automação virá em capítulos futuros).

```bash
#!/bin/bash
set -e

echo "--- Iniciando provisionamento em $(hostname) ---"

# 1. Resolução de nomes local para todas as máquinas do laboratório
cat <<EOF > /etc/hosts
127.0.0.1       localhost
192.168.200.10  master.docker-lab.example   master
192.168.200.21  node01.docker-lab.example   node01
192.168.200.22  node02.docker-lab.example   node02
192.168.200.50  registry.docker-lab.example registry
EOF

# 2. Utilitários básicos, conforme a família da distribuição
if [ -f /etc/debian_version ]; then
    apt-get update -y
    apt-get install -y ca-certificates curl gnupg vim
elif [ -f /etc/redhat-release ]; then
    dnf install -y ca-certificates curl vim
fi

echo "--- Provisionamento concluído! ---"
```

> O provision.sh deve ter privilegios de execução

```bash
paulo@ubuntu:~/Documents/docker-lab$ ls -l
total 20
-rw-rw-r-- 1 paulo paulo 1310 Dec  1 15:39 Vagrantfile
drwxrwxr-x 2 paulo paulo 4096 Dec  1 15:34 file
drwxrwxr-x 2 paulo paulo 4096 Dec  1 15:34 imagens
-rw-rw-r-- 1 paulo paulo  708 Dec  1 15:41 provision.sh
drwxrwxr-x 2 paulo paulo 4096 Dec  1 15:34 recursos
paulo@ubuntu:~/Documents/docker-lab$ sudo chmod a+x provision.sh 
paulo@ubuntu:~/Documents/docker-lab$ ls -l provision.sh
-rwxrwxr-x 1 paulo paulo 708 Dec  1 15:41 provision.sh
```

### Hosts da sua máquina

Para acessar as VMs pelo nome a partir do seu computador, acrescente ao arquivo `hosts`:

```
# Docker Lab
192.168.200.10  master.docker-lab.example
192.168.200.21  node01.docker-lab.example
192.168.200.22  node02.docker-lab.example
192.168.200.50  registry.docker-lab.example
```
![Ambiente](../imagens/hosts.png)

> Em **Linux** e **macOS** o arquivo é `/etc/hosts`. No **Windows** é `C:\Windows\System32\drivers\etc\hosts`.

### Chaves SSH (opcional)

```bash
paulo@ubuntu:~$ cd Documents/docker-lab/file/
paulo@ubuntu:~/Documents/docker-lab/file$ ssh-keygen -q -t rsa -f key -N ''
paulo@ubuntu:~/Documents/docker-lab/file$ ls
key  key.pub
```

## Baixando as boxes

As boxes (imagens do Vagrant) ficam disponíveis em <https://portal.cloud.hashicorp.com/vagrant/discover>. Precisamos das versões para o provider `libvirt`.

Adicionando a imagem debian:

```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant box add debian/bookworm64
==> box: Loading metadata for box 'debian/bookworm64'
    box: URL: https://vagrantcloud.com/api/v2/vagrant/debian/bookworm64
==> box: Adding box 'debian/bookworm64' (v12.20260519.1) for provider: libvirt (amd64)
    box: Downloading: https://vagrantcloud.com/debian/boxes/bookworm64/versions/12.20260519.1/providers/libvirt/amd64/vagrant.box
==> box: Box download is resuming from prior download progress
    box: Calculating and comparing box checksum...
==> box: Successfully added box 'debian/bookworm64' (v12.20260519.1) for 'libvirt (amd64)'!
```

Adicionando a imagem alamalinux:

```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant box add almalinux/8
==> box: Loading metadata for box 'almalinux/8'
    box: URL: https://vagrantcloud.com/api/v2/vagrant/almalinux/8
This box can work with multiple providers! The providers that it
can work with are listed below. Please review the list and choose
the provider you will be working with.

1) hyperv
2) libvirt
3) virtualbox
4) vmware_desktop

Enter your choice: 2
==> box: Adding box 'almalinux/8' (v8.10.20260928) for provider: libvirt (amd64)
    box: Downloading: https://vagrantcloud.com/almalinux/boxes/8/versions/8.10.20260928/providers/libvirt/amd64/vagrant.box
==> box: Box download is resuming from prior download progress
    box: Calculating and comparing box checksum...
==> box: Successfully added box 'almalinux/8' (v8.10.20260928) for 'libvirt (amd64)'!
```

> Quando o Vagrant perguntar o provider, escolha `libvirt`:

Confirme as boxes instaladas:

```bash
paulo@ubuntu:~/Documents/docker-lab$ ls -lh ~/.vagrant.d/boxes/
total 8.0K
drwxrwxr-x 3 paulo paulo 4.0K Dec  2 10:49 almalinux-VAGRANTSLASH-8
drwxrwxr-x 3 paulo paulo 4.0K Dec  2 10:42 debian-VAGRANTSLASH-bookworm64
```

## Subindo o ambiente

> **Atenção:** o `Vagrantfile` já foi criado manualmente. **Não execute `vagrant init`**: esse comando serve para gerar um Vagrantfile novo e falha se o arquivo já existir.

Para subir todas as VMs de uma vez, use `vagrant up`. Aqui vamos subir apenas as duas que precisamos agora: `vagrant up node01`

![Up1](../imagens/vagrant-up-node01.png)

Após todo processo a máquina fica pronta

![Up2](../imagens/node01-pronta.png)

Subindo a máquina 02: `vagrant up node02`

![Up3](../imagens/vagrant-up-node02.png)

`node02: --- Iniciando provisionamento em node02.docker-lab.example ---`

![Up4](../imagens/node02-pronta.png)

> **Observação:** durante o `vagrant up` pode aparecer o alerta `[fog][WARNING] Unrecognized arguments: libvirt_ip_command`. Ele **não é um erro**: o laboratório segue normalmente.

Se o Vagrant sugerir reprovisionar, execute `vagrant provision`. Confirme o estado das máquinas: `vagrant status`

![Status](../imagens/vagrant-status.png)

No `virt-manager` também é possível ver as VMs em execução.

![status](../imagens/libvirt-status.png)

> No Debian, o Vagrant usa `rsync` para sincronizar arquivos entre o host e a VM. Se necessário, instale com `sudo apt install rsync`.

## Acessando as máquinas

- **Usuário:** `vagrant`
- **Senha:** `vagrant`

Dentro da pasta do `Vagrantfile`, conecte-se com `vagrant ssh <nome-da-maquina>`:

```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant ssh node01
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
Linux node01 6.1.0-47-amd64 #1 SMP PREEMPT_DYNAMIC Debian 6.1.170-3 (2026-05-08) x86_64

The programs included with the Debian GNU/Linux system are free software;
the exact distribution terms for each program are described in the
individual files in /usr/share/doc/*/copyright.

Debian GNU/Linux comes with ABSOLUTELY NO WARRANTY, to the extent
permitted by applicable law.
vagrant@node01:~$ 
```

Podemos confirmar a plataforma

```bash
vagrant@node01:~$ cat /etc/os-release 
PRETTY_NAME="Debian GNU/Linux 12 (bookworm)"
NAME="Debian GNU/Linux"
VERSION_ID="12"
VERSION="12 (bookworm)"
VERSION_CODENAME=bookworm
ID=debian
HOME_URL="https://www.debian.org/"
SUPPORT_URL="https://www.debian.org/support"
BUG_REPORT_URL="https://bugs.debian.org/"
```

Atualize o sistema no `node01` (Debian):

```bash
vagrant@node01:~$ sudo apt update
Hit:1 https://deb.debian.org/debian bookworm InRelease
Hit:2 https://security.debian.org/debian-security bookworm-security InRelease
Hit:3 https://deb.debian.org/debian bookworm-updates InRelease
Hit:4 https://deb.debian.org/debian bookworm-backports InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
49 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

Instale as atualizações

```bash
vagrant@node01:~$ sudo apt upgrade 
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
Calculating upgrade... Done
The following NEW packages will be installed:
  firmware-linux-free linux-image-6.1.0-57-amd64
The following packages will be upgraded:
  apt apt-utils base-files bind9-dnsutils bind9-host bind9-libs chrony
  krb5-locales libapt-pkg6.0 libbrotli1 libexpat1 libgcrypt20 libgnutls30
  libgssapi-krb5-2 libk5crypto3 libkrb5-3 libkrb5support0 liblzma5
  libnghttp2-14 libpam-modules libpam-modules-bin libpam-runtime libpam0g
  libpcre2-8-0 libperl5.36 libpng16-16 libpython3.11-minimal
  libpython3.11-stdlib libsasl2-2 libsasl2-modules-db libssh2-1 libssl3
  libxml2 libzstd1 linux-base linux-image-amd64 openssl perl perl-base
  perl-modules-5.36 python3-httplib2 python3-urllib3 python3.11
  python3.11-minimal qemu-utils rsyslog tzdata xz-utils zlib1g
49 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.
Need to get 101 MB of archives.
After this operation, 411 MB of additional disk space will be used.
Do you want to continue? [Y/n]
```
![node02](../imagens/node01-atualizado.png)

No `node02` (AlmaLinux)., o
```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant ssh node02
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
[vagrant@node02 ~]$ cat /etc/os-release 
NAME="AlmaLinux"
VERSION="8.10 (Cerulean Leopard)"
ID="almalinux"
ID_LIKE="rhel centos fedora"
VERSION_ID="8.10"
PLATFORM_ID="platform:el8"
PRETTY_NAME="AlmaLinux 8.10 (Cerulean Leopard)"
ANSI_COLOR="0;34"
```

O `dnf` atualiza e instala pacotes novos no mesmo comando: `sudo dnf upgrade -y`

```bash
Transaction Summary
================================================================================
Install   3 Packages
Upgrade  82 Packages

Total download size: 858 M
Is this ok [y/N]: 
```

![node02](../imagens/node02-atualizado.png)

## Principais comandos do Vagrant

| Comando | Descrição |
| ------- | --------- |
| `vagrant up [nome]` | Cria e inicia as máquinas. Na primeira vez baixa a box e executa o provisionamento. |
| `vagrant status` | Mostra o estado das máquinas (rodando, desligada, não criada). |
| `vagrant ssh <nome>` | Abre um terminal na VM. |
| `vagrant halt` | Desliga a VM de forma segura (como um shutdown). |
| `vagrant reload` | Reinicia a VM relendo o Vagrantfile (necessário após mudar CPU, RAM ou rede). |
| `vagrant provision` | Reexecuta o `provision.sh` sem reiniciar a VM. |
| `vagrant suspend` | Pausa a VM salvando o estado em disco. |
| `vagrant resume` | Retoma uma VM suspensa. |
| `vagrant destroy` | Remove as VMs e seus discos (não apaga o Vagrantfile). |
| `vagrant box list` | Lista as boxes baixadas. |


```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant box list
almalinux/8       (libvirt, 8.10.20260928, (amd64))
debian/bookworm64 (libvirt, 12.20260519.1, (amd64))
```

---

# Parte 6 - Instalando o Docker Engine

Com o laboratório no ar, vamos instalar o **Docker Engine**. Existem **duas formas principais** de instalá-lo no Linux, e neste capítulo você vai praticar as duas.

| | **Script de conveniência** | **Repositório oficial** |
| - | -------------------------- | ----------------------- |
| Como funciona | Um script de `get.docker.com` detecta a distribuição, configura o repositório e instala os pacotes | Você adiciona manualmente a chave GPG e o repositório oficial ao gerenciador de pacotes (`apt` ou `dnf`) e instala |
| Vantagens | Rápido: poucos comandos | Origem verificável (chave GPG), versão pode ser fixada, atualizações pelo próprio `apt`/`dnf`, processo auditável |
| Limitações | Não recomendado para produção; não foi feito para atualizar uma instalação existente; menos controle sobre o que é instalado | Mais passos manuais |
| Indicado para | Laboratórios, testes e desenvolvimento | Ambientes corporativos e de produção |

No nosso laboratório, cada VM usa um método:

| VM | Sistema | Método |
| -- | ------- | ------ |
| `master` | Debian 12 | Script de conveniência |
| `node01` | Debian 12 | Repositório oficial (`apt`) |
| `node02` | AlmaLinux 8 | Repositório oficial (`dnf`) |

> **Para a prova (domínio "Instalação e configuração"):** domine a instalação pelo repositório oficial, que é a referência para ambientes de produção, e saiba reconhecer o que o script de conveniência automatiza.

Existem ainda outras formas, usadas em casos específicos:

- **Pacote baixado manualmente (`.deb` ou `.rpm`):** para servidores sem acesso ao repositório (ambientes isolados). Cada atualização exige baixar os novos arquivos.
- **Binários estáticos:** para distribuições sem pacote oficial.
- **Docker Desktop:** para Windows e macOS.

> **Por que não usar o pacote `docker.io` do Debian?** Ele é mantido pela distribuição, costuma estar atrasado em relação à versão oficial e pode entrar em conflito com os pacotes do Docker. Se existir no sistema, remova-o antes de instalar a versão oficial.

Se ainda não subiu as três VMs:

```bash
cd ~/docker-lab
vagrant up master node01 node02
```

## Método 1 - Script de conveniência (`master`)

A página oficial de instalação está em <https://docs.docker.com/engine/install/>.

O **script de conveniência** é uma forma simples e rápida de instalar o Docker em ambientes de desenvolvimento e estudo. Ele detecta automaticamente a distribuição Linux em uso e instala todos os pacotes necessários. Os passos a seguir são executados **somente na VM `master`**. Abra um terminal e acesse-a:

```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant ssh master
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
Linux master 6.1.0-47-amd64 #1 SMP PREEMPT_DYNAMIC Debian 6.1.170-3 (2026-05-08) x86_64

The programs included with the Debian GNU/Linux system are free software;
the exact distribution terms for each program are described in the
individual files in /usr/share/doc/*/copyright.

Debian GNU/Linux comes with ABSOLUTELY NO WARRANTY, to the extent
permitted by applicable law.
Last login: Wed Dec  2 12:55:07 2026 from 192.168.121.1
vagrant@master:~$ 
```

### 1. Prepare a máquina

Antes de baixar o script, atualize o sistema 

```bash
vagrant@master:~$ sudo apt update 
Hit:1 https://deb.debian.org/debian bookworm InRelease                       
Hit:2 https://deb.debian.org/debian bookworm-updates InRelease               
Hit:3 https://security.debian.org/debian-security bookworm-security InRelease
Hit:4 https://deb.debian.org/debian bookworm-backports InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
49 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

![apt update](../imagens/master-update.png)

```bash
vagrant@master:~$ sudo apt upgrade 
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
Calculating upgrade... Done
The following NEW packages will be installed:
  firmware-linux-free linux-image-6.1.0-57-amd64
The following packages will be upgraded:
  apt apt-utils base-files bind9-dnsutils bind9-host bind9-libs chrony
  krb5-locales libapt-pkg6.0 libbrotli1 libexpat1 libgcrypt20 libgnutls30
  libgssapi-krb5-2 libk5crypto3 libkrb5-3 libkrb5support0 liblzma5
  libnghttp2-14 libpam-modules libpam-modules-bin libpam-runtime libpam0g
  libpcre2-8-0 libperl5.36 libpng16-16 libpython3.11-minimal
  libpython3.11-stdlib libsasl2-2 libsasl2-modules-db libssh2-1 libssl3
  libxml2 libzstd1 linux-base linux-image-amd64 openssl perl perl-base
  perl-modules-5.36 python3-httplib2 python3-urllib3 python3.11
  python3.11-minimal qemu-utils rsyslog tzdata xz-utils zlib1g
49 upgraded, 2 newly installed, 0 to remove and 0 not upgraded.
Need to get 101 MB of archives.
After this operation, 411 MB of additional disk space will be used.
Do you want to continue? [Y/n] 
```

Instale algumas ferramentas básicas: `sudo apt install -y vim curl wget`

![Pacotes básicos](../imagens/master-install.png)

### 2. Baixe, inspecione e execute

```bash
# 1. baixa o script

vagrant@master:~$ curl -fsSL https://get.docker.com -o get-docker.sh 
vagrant@master:~$ ls -l
total 24
-rw-r--r-- 1 vagrant vagrant 23972 Dec  2 13:18 get-docker.sh
```

2. leia o que ele faz (q para sair)

![Pacotes básicos](../imagens/master-install.png)

```bash
# 3. simula: mostra os passos sem instalar

vagrant@master:~$ sh get-docker.sh --dry-run
# Executing docker install script, commit: 8ad27bd3ac871feabe62f1d926c4067800c1732f
apt-get -qq update >/dev/null
DEBIAN_FRONTEND=noninteractive apt-get -y -qq install ca-certificates curl >/dev/null
install -m 0755 -d /etc/apt/keyrings
curl -fsSL "https://download.docker.com/linux/debian/gpg" -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/debian bookworm stable" > /etc/apt/sources.list.d/docker.list
apt-get -qq update >/dev/null
...
```

4. Executa com privilégios de root

![Pacotes básicos](../imagens/master-install1.png)

O `-fsSL` combina quatro opções do `curl`, e o `-o` define o arquivo de destino:

| Opção | Função |
| ----- | ------ |
| `-f` | Falha com erro se o servidor responder com erro HTTP (em vez de gravar a página de erro no arquivo) |
| `-s` | Modo silencioso (sem barra de progresso) |
| `-S` | Mesmo no modo silencioso, mostra mensagens de erro |
| `-L` | Segue redirecionamentos |
| `-o arquivo` | Grava a saída em um arquivo, em vez de mostrar no terminal |

No final, o terminal exibe as informações que confirmam o sucesso da operação, e a mensagem de que o Docker Engine foi instalado e está pronto para uso:

```bash
 dockerd-rootless-setuptool.sh install

Visit https://docs.docker.com/go/rootless/ to learn about rootless mode.


To run the Docker daemon as a fully privileged service, but granting non-root
users access, refer to https://docs.docker.com/go/daemon-access/

WARNING: Access to the remote API on a privileged Docker daemon is equivalent
         to root access on the host. Refer to the 'Docker daemon attack surface'
         documentation for details: https://docs.docker.com/go/attack-surface/

================================================================================
```

O script habilita e inicia o serviço automaticamente:

```
+ sh -c 'systemctl enable --now docker.service 2>/dev/null'
INFO: Docker daemon enabled and started
```

> **Atenção:** o script faz isso **tanto em Debian/Ubuntu quanto em RHEL-like** (AlmaLinux, Rocky, RHEL), desde que o sistema use `systemd`. O comportamento "o serviço não sobe sozinho" só ocorre na instalação **por repositório** em RHEL-like (veja o Método 2).

### Opções do script

| Opção | Função |
| ----- | ------ |
| `--dry-run` | Mostra os comandos que seriam executados, sem instalar nada |
| `--version X` | Instala uma versão específica (também aceita a variável de ambiente `VERSION`) |
| `--channel stable\|test` | Escolhe o canal de instalação (padrão: `stable`; use `test` com cautela) |
| `--setup-repo` | Configura o repositório e **não** instala o Docker; a instalação é feita depois com `apt`/`dnf` |
| `--no-autostart` | Não habilita nem inicia o serviço |
| `--mirror` | Usa um espelho de download compatível com o script (`Aliyun` ou `AzureChinaCloud`) |

Cuidados ao usar o script:

- Se o comando `docker` já existir, o script avisa e **aguarda 20 segundos** (você pode cancelar com `Ctrl+C`). Ele **não foi projetado para atualizar** uma instalação existente.
- O próprio script informa que **não é recomendado para produção**.
- Existe um atalho que baixa e executa tudo em uma única linha:

  ```bash
  curl -fsSL https://get.docker.com | sudo sh
  ```

> Ele funciona, mas executa como root um código da internet **sem que você o tenha lido**. Prefira baixar, inspecionar e só então executar.

Concluímos a instalação do Docker pelo **script de conveniência**. Os passos de pós-instalação estão mais adiante, e valem para os dois métodos.

---

## Método 2 - Repositório oficial

A página oficial é <https://docs.docker.com/engine/install/>. O método tem sempre as mesmas quatro etapas, em qualquer distribuição:

1. **Remover** pacotes conflitantes de outras origens;
2. **Confiar** na chave GPG oficial do Docker (garante que os pacotes são autênticos);
3. **Cadastrar** o repositório oficial no gerenciador de pacotes;
4. **Instalar** os pacotes e verificar o serviço.

### Instalação no Debian (`node01`)

Suba e acesse a VM (se ainda não estiver no ar, `vagrant up node01`):

```bash
vagrant ssh node01
```

**0. Atualize as listas e os pacotes do sistema:**

```bash
vagrant@node01:~$ sudo apt update 
Hit:1 https://deb.debian.org/debian bookworm InRelease                         
Hit:2 https://security.debian.org/debian-security bookworm-security InRelease  
Hit:3 https://deb.debian.org/debian bookworm-updates InRelease
Hit:4 https://deb.debian.org/debian bookworm-backports InRelease
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
All packages are up to date.
```

**1. Remova pacotes conflitantes (se existirem):**

```bash
sudo apt remove -y docker.io docker-compose docker-doc podman-docker containerd runc
```

**2. Adicione a chave GPG oficial do Docker:**

```bash
vagrant@node01:~$ sudo apt install ca-certificates curl
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
ca-certificates is already the newest version (20250419~deb12u2).
curl is already the newest version (7.88.1-10+deb12u15).
0 upgraded, 0 newly installed, 0 to remove and 0 not upgraded.
```

O pacote `ca-certificates` permite ao sistema validar os certificados dos sites (HTTPS/TLS), e o `curl` baixa a chave.

```bash
vagrant@node01:~$ sudo install -m 0755 -d /etc/apt/keyrings
vagrant@node01:~$ sudo curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
vagrant@node01:~$ sudo chmod a+r /etc/apt/keyrings/docker.asc
```

| Comando | O que faz |
| ------- | --------- |
| `install -m 0755 -d /etc/apt/keyrings` | Cria a pasta onde as chaves de terceiros ficam guardadas, com as permissões corretas |
| `curl ... -o /etc/apt/keyrings/docker.asc` | Baixa a chave pública oficial do Docker |
| `chmod a+r ...` | Permite que todos os usuários (inclusive o serviço de atualização do `apt`) leiam a chave |

**3. Adicione o repositório:**

```bash
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
```

![Repositório do Docker](../imagens/docker-repo.png)

Esse arquivo diz ao sistema: "além dos servidores padrão, você também pode buscar programas neste endereço do Docker". Os campos são:

| Campo | Significado |
| ----- | ----------- |
| `Types: deb` | Pacotes binários `.deb` |
| `URIs` | Endereço do repositório oficial do Docker para Debian |
| `Suites` | Codinome da versão do Debian (aqui, `bookworm`) |
| `Components: stable` | Canal estável |
| `Architectures` | Arquitetura da máquina (ex.: `amd64`) |
| `Signed-By` | Chave usada para validar este repositório (e só ele) |

> O repositório oficial atual usa o formato **deb822** (arquivo `.sources`). Ele substitui o antigo formato de uma linha (`.list`) com `apt-key`, que está obsoleto.

**4. Atualize as listas de pacotes e confirme o repositório:**

![Atualização-do-repositório do Docker](../imagens/repo-atualizado.png)

Procure a linha na saída:

```
Get:1 https://download.docker.com/linux/debian bookworm InRelease [46.6 kB] 
```

Ela confirma que o seu Debian (`bookworm`) agora consulta os servidores oficiais do Docker e baixa a lista de pacotes de lá. Se **não** houver erros de `GPG` nem `404`, a chave e o repositório estão corretos.

**5. Instale o Docker Engine e os plugins:**

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

![Instalando o Docker](../imagens/docker-install.png)

Repare que o `apt` instala pacotes adicionais, como dependências:

```
The following additional packages will be installed:
  dbus-user-session docker-ce-rootless-extras git git-man liberror-perl patch
  pigz
Suggested packages:
  cgroupfs-mount | cgroup-lite docker-model-plugin git-daemon-run
  | git-daemon-sysvinit git-doc git-email git-gui gitk gitweb git-cvs
  git-mediawiki git-svn ed diffutils-doc
The following NEW packages will be installed:
  containerd.io dbus-user-session docker-buildx-plugin docker-ce docker-ce-cli
  docker-ce-rootless-extras docker-compose-plugin git git-man liberror-perl
  patch pigz
```

| Pacote | Função |
| ------ | ------ |
| `docker-ce` | O motor (*Community Edition*): o daemon `dockerd`, que roda em segundo plano e gerencia os containers |
| `docker-ce-cli` | O cliente de linha de comando (`docker container run`, `docker container ls`...), que fala com o daemon |
| `containerd.io` | O executor de baixo nível: o Docker delega a ele o ciclo de vida dos containers (e inclui o `runc`) |
| `docker-buildx-plugin` | Build avançado de imagens (`docker buildx`) |
| `docker-compose-plugin` | Docker Compose v2 (`docker compose`) |
| `docker-ce-rootless-extras` | Instalado como dependência: ferramentas para o **modo rootless** (daemon sem privilégios de root) |

![Instalação concluída](../imagens/sucesso-docker.png)

**6. Verifique o serviço:**

![Instalação concluída](../imagens/docker-status1.png)

No Debian, o serviço é habilitado e iniciado automaticamente após a instalação.

### Instalação no AlmaLinux (`node02`)

Aqui repetimos o processo, agora na família RHEL. Acesse a VM node02:

**0. Acessa, e atualize o sistema:**

```bash
paulo@ubuntu:~/Documents/docker-lab$ vagrant ssh node02
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
Last login: Wed Dec  2 10:58:05 2026 from 192.168.121.1
[vagrant@node02 ~]$ sudo dnf update
Last metadata expiration check: 3:06:09 ago on Wed 02 Dec 2026 10:47:37 AM UTC.
Dependencies resolved.
Nothing to do.
Complete!
```

**1. Remova pacotes conflitantes (se existirem):**

![Instalação-alma](../imagens/remocao-dnf.png)


> Caso algum pacote não esteja instalado, o `dnf` apenas informa e segue em frente.

**2. Instale o utilitário de repositórios e adicione o repositório oficial:**

```bash
[vagrant@node02 ~]$ sudo dnf -y install dnf-plugins-core
Last metadata expiration check: 3:08:21 ago on Wed 02 Dec 2026 10:47:37 AM UTC.
Package dnf-plugins-core-4.0.21-25.el8.noarch is already installed.
Dependencies resolved.
Nothing to do.
Complete!
[vagrant@node02 ~]$ sudo dnf config-manager --add-repo https://download.docker.com/linux/alma/docker-ce.repo
Adding repo from: https://download.docker.com/linux/alma/docker-ce.repo
```

O `dnf-plugins-core` fornece o comando `config-manager`, que gerencia repositórios.

> **Sobre o `yum-utils` e o `epel-release`:** materiais antigos instalam `sudo yum install yum-utils epel-release`. O `yum-utils` é o conjunto de extensões do gerenciador de pacotes, equivalente ao `dnf-plugins-core`. O **EPEL** (*Extra Packages for Enterprise Linux*) é um repositório da comunidade Fedora com pacotes extras, mas **não é necessário** para instalar o Docker Engine: a documentação oficial não o exige.

O AlmaLinux é compatível com o RHEL e usa o repositório **centos** do Docker. Se o seu ambiente for RHEL de fato, use o repositório `rhel`.

**3. Instale o Docker Engine:**

```bash
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

![Docker-no-AlmaLinux](../imagens/docker-dnf-install.png)

Se o `dnf` perguntar sobre a chave GPG do Docker, confira se o *fingerprint* exibido é este antes de aceitar:

```
060A 61C5 1B55 8A7F 742B 77AA C52F EB6B 621E 9F35
```

![Dnf-fingerprint](../imagens/finger-docker.png)

Instalação concluida com sucesso

![Dnf-instalado](../imagens/docker-instalado.png)


**4. Habilite e inicie o serviço** (diferente do Debian, na instalação por repositório isso **não** é automático):

```bash
[vagrant@node02 ~]$ sudo systemctl enable --now docker
Created symlink /etc/systemd/system/multi-user.target.wants/docker.service → /usr/lib/systemd/system/docker.service.
[vagrant@node02 ~]$ sudo systemctl start docker
```

O `enable --now` faz as duas coisas de uma vez: inicia o serviço agora e o configura para subir junto com o sistema.

Podemos ver o estado do serviço no sistema:

![Dnf-status](../imagens/docker-instalado.png)

> **Versões suportadas:** a página oficial para CentOS lista o CentOS Stream 9 e 10 como versões mantidas. O AlmaLinux 8 do nosso laboratório funcionou normalmente, mas, em produção, confira a documentação oficial para escolher uma versão listada como suportada.

---

## Versão específica, atualização e remoção

Estes procedimentos valem para a instalação por repositório e são frequentes na administração do dia a dia.

### Instalar uma versão específica

**Debian/Ubuntu:**

```bash
apt list --all-versions docker-ce                       # lista as versões disponíveis
VERSION_STRING=5:29.10.1-1~debian.12~bookworm           # exemplo: copie da lista
sudo apt install docker-ce=$VERSION_STRING docker-ce-cli=$VERSION_STRING \
  containerd.io docker-buildx-plugin docker-compose-plugin
sudo apt-mark hold docker-ce docker-ce-cli containerd.io    # evita atualização acidental
```

**AlmaLinux/RHEL-like:**

```bash
dnf list docker-ce --showduplicates | sort -r           # lista as versões disponíveis
sudo dnf install docker-ce-<VERSION_STRING> docker-ce-cli-<VERSION_STRING> \
  containerd.io docker-buildx-plugin docker-compose-plugin
```

### Atualizar

Como o repositório está cadastrado, o Docker é atualizado junto com o sistema, pelo gerenciador de pacotes:

```bash
sudo apt update && sudo apt upgrade -y        # Debian
sudo dnf upgrade -y                           # AlmaLinux
```

> A atualização reinicia o daemon e, por padrão, **os containers em execução são interrompidos**. Existe o recurso `live-restore` para evitar isso, que veremos na configuração do daemon.

### Instalar a partir de pacotes baixados (ambientes sem acesso ao repositório)

**Debian:** baixe os arquivos em `https://download.docker.com/linux/debian/dists/` (escolha a versão do Debian, depois `pool/stable/` e a arquitetura): `containerd.io`, `docker-ce`, `docker-ce-cli`, `docker-buildx-plugin` e `docker-compose-plugin`.

```bash
sudo dpkg -i ./containerd.io_<versão>_<arq>.deb \
  ./docker-ce_<versão>_<arq>.deb \
  ./docker-ce-cli_<versão>_<arq>.deb \
  ./docker-buildx-plugin_<versão>_<arq>.deb \
  ./docker-compose-plugin_<versão>_<arq>.deb
```

**AlmaLinux/RHEL-like:** baixe o `.rpm` em `https://download.docker.com/linux/centos/` e instale:

```bash
sudo dnf install /caminho/para/o/pacote.rpm
sudo systemctl enable --now docker
```

> Cada atualização feita assim exige baixar os novos arquivos manualmente.

### Remover o Docker

```bash
# Debian
sudo apt purge docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-ce-rootless-extras

# AlmaLinux
sudo dnf remove docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-ce-rootless-extras
```

Os pacotes são removidos, mas **imagens, containers, volumes e arquivos de configuração são preservados**. Para apagá-los de vez (**perda de dados**):

```bash
sudo rm -rf /var/lib/docker
sudo rm -rf /var/lib/containerd
```

No Debian, remova também o repositório e a chave:

```bash
sudo rm /etc/apt/sources.list.d/docker.sources
sudo rm /etc/apt/keyrings/docker.asc
```

---

## Pós-instalação

### Usar o Docker sem `sudo`

Por padrão, o socket do Docker pertence ao `root` e ao grupo `docker`. A instalação cria o grupo `docker`, mas **não** adiciona nenhum usuário a ele. Para usar o Docker com seu usuário (em qualquer das três VMs):

```bash
# Aplicar o grupo na sessão atual (ou saia e entre novamente)

[vagrant@node02 ~]$ sudo usermod -aG docker $USER
[vagrant@node02 ~]$ newgrp docker
```

no deian

```bash
vagrant@node01:~$ sudo usermod -aG docker $USER
vagrant@node01:~$ newgrp docker
```

> **Segurança (cai na prova):** o grupo `docker` equivale a **acesso root** no host. Quem pode executar `docker container run -v /:/host ...` consegue ler e alterar qualquer arquivo do sistema. Adicione somente usuários de confiança. Em produção, considere o **modo rootless**, que veremos mais adiante.

### Autocompletar comandos (completion)

Com o *completion*, a tecla `Tab` completa comandos, subcomandos, opções e nomes de containers. O próprio CLI gera o script:

```bash
sudo dnf install -y bash-completion        

# Debian (no AlmaLinux costuma já vir instalado)
mkdir -p ~/.local/share/bash-completion/completions
docker completion bash > ~/.local/share/bash-completion/completions/docker
```

Encerre a sessão e inicie uma nova (`exit` e `vagrant ssh <nome>`). Teste digitando `docker container r` seguido de `Tab`.

![Auto-completion](../imagens/docker-completion.png)

> O comando `docker completion` também gera scripts para `zsh`, `fish` e `powershell`. Materiais antigos instalam o completion do `docker-machine`, que **não** é o do CLI do Docker e está descontinuado.

---

## Verificando a instalação

### 1. Versão

```bash
vagrant@node01:~$ docker version 
Client: Docker Engine - Community
 Version:           29.10.1
 API version:       1.57
 Go version:        go1.27.4
 Git commit:        c48360f
 Built:             Tue Nov 24 19:44:25 2026
 OS/Arch:           linux/amd64
 Context:           default
permission denied while trying to connect to the docker API at unix:///var/run/docker.sock
```

O `docker version` mostra duas seções: **Client** (o CLI) e **Server** (o daemon). Se a seção *Server* não aparecer, o CLI não consegue falar com o daemon: serviço parado ou falta de permissão no socket.

### 2. Informações do ambiente

![Info-docker](../imagens/docker-info.png)

Campos que você deve saber interpretar:

| Campo | Significado |
| ----- | ----------- |
| `Server Version` | Versão do Docker Engine |
| `Storage Driver` | Driver de armazenamento. Em instalações **novas** do Engine 29 ou superior, o padrão é o *containerd image store* (snapshotter `overlayfs`); instalações **atualizadas** de versões anteriores continuam com `overlay2` |
| `Cgroup Driver` / `Cgroup Version` | Gerenciador de cgroups (`systemd` ou `cgroupfs`) e versão (v1 ou v2) |
| `Runtimes` / `Default Runtime` | Runtime OCI usado (`runc`) |
| `Swarm` | Estado do modo Swarm (`inactive` por padrão) |
| `Docker Root Dir` | Diretório de dados do Docker (padrão `/var/lib/docker`) |
| `Security Options` | Recursos de segurança ativos (seccomp, cgroupns, etc.) |
| `Containers` / `Images` | Quantidade de containers (rodando, pausados, parados) e imagens locais |

### 3. O primeiro container

Para garantir que o Docker foi instalado corretamente e está funcional, rodamos o primeiro container: `docker container run hello-world`

```bash
vagrant@node01:~$ docker container run hello-world
Unable to find image 'hello-world:latest' locally
latest: Pulling from library/hello-world
4f55086f7dd0: Pull complete 
d5e71e642bf5: Download complete 
Digest: sha256:1e4c05b897a751332ce85c7e9449da2d93514ea2dea6dbb0e2753c9e949b2bfa
Status: Downloaded newer image for hello-world:latest

Hello from Docker!
This message shows that your installation appears to be working correctly.
```

Se tudo estiver certo, você verá uma mensagem de boas-vindas. O que aconteceu nos bastidores:

1. O **CLI** enviou o comando ao **daemon** pelo socket. O daemon olhou primeiro **dentro da própria máquina** se a imagem `hello-world` já existia (*Unable to find image...*).
2. Como não encontrou, o daemon a **baixou do Docker Hub** (*Pulling from library/...*). Repare que veio a versão `latest`, pois nenhuma versão foi especificada.
3. O daemon criou um **container** a partir da imagem.
4. O container executou o programa que estava dentro dela, que apenas imprimiu a mensagem de boas-vindas.
5. O daemon encaminhou a saída ao seu terminal e o container **terminou** (ele só existe enquanto o processo roda).

Confira o resultado:

```bash
# imagem hello-world baixada

vagrant@node01:~$ docker image ls 
                                                            i Info →   U  In Use
IMAGE                ID             DISK USAGE   CONTENT SIZE   EXTRA
hello-world:latest   1e4c05b897a7       25.9kB         9.49kB    U  
```
> docker container ls -a         # container parado (Exited)

Agora repita o teste com duas opções muito usadas, que também aparecem em outras instruções:

```bash
vagrant@node01:~$ docker container run --rm -it hello-world

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/

failed to resize tty, using default size
```

> **Observação:** a imagem `hello-world` apenas imprime uma mensagem e sai; para testar `-it` de forma interativa, costuma-se usar uma imagem de shell como alpine ou ubuntu com `sh/bash`.

- `-rm`: remove o container assim que ele terminar, evitando acumular containers parados e inúteis. Confirme com `docker container ls -a`: não surgiu um novo container.
- `-it`: combinação de `-i` (interativo) e `-t` (terminal). Garante que você veja o que o container "diz" e possa interagir com ele, se necessário.

Esse teste confirmou **três coisas**:

- O serviço do Docker está ativo;
- A sua conexão com a internet consegue baixar imagens do Docker Hub;
- O seu usuário já tem permissão para rodar comandos (você não precisou usar `sudo`).

Repita o teste no `node02` (AlmaLinux):

> Detalhes de `run`, `--rm`, `-it` e das demais opções serão estudados no Capítulo 02.

### 4. Containers não são VMs: veja na prática

Compare o kernel do host com o de dentro de um container:

```bash
vagrant@node01:~$ uname -r 
6.1.0-57-amd64
vagrant@node01:~$ docker container run --rm alpine uname -r
Unable to find image 'alpine:latest' locally
latest: Pulling from library/alpine
881fc932939e: Pull complete 
c35a7d82b8fa: Download complete 
86ff264fe568: Download complete 
Digest: sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf
Status: Downloaded newer image for alpine:latest
6.1.0-57-amd64
```

A saída mostra que o container compartilha exatamente o mesmo kernel do host (6.1.0-57-amd64), apesar de usar um sistema de arquivos de base diferente (alpine:latest).
O que acontece em cada etapa

- `uname -r` no host (node01): retorna 6.1.0-57-amd64, indicando a versão do kernel Linux em execução na máquina hospedeira (ou VM Vagrant).
- `Unable to find image 'alpine:latest' locally` e `Pull complete`: como a imagem alpine ainda não estava baixada localmente, o Docker a buscou no registro (Docker Hub), baixou as camadas e criou o container.
- `docker container run --rm alpine uname -r`: executa `uname -r` dentro do container Alpine e devolve o mesmo `6.1.0-57-amd64`. A flag `--rm` remove o container automaticamente assim que o comando termina.

A saída é **a mesma**. Agora veja o isolamento de PIDs:

```bash
vagrant@node01:~$ docker container run --rm alpine ps aux
PID   USER     TIME  COMMAND
    1 root      0:00 ps aux
```

Dentro do container, o processo principal aparece com **PID 1** e você só enxerga os processos dele, graças ao namespace `pid`.

## O arquivo `daemon.json` (visão inicial)

O daemon é configurado pelo arquivo `/etc/docker/daemon.json` (não existe por padrão; você o cria quando necessário). Exemplo para o nosso laboratório, que usa um registry privado sem TLS em `192.168.200.50:5000`:

```json
{
  "insecure-registries": ["192.168.200.50:5000"],
  "exec-opts": ["native.cgroupdriver=systemd"]
}
```

- `"insecure-registries"`: ["192.168.200.50:5000"]: autoriza o Docker a se conectar a um repositório privado de imagens (registry) em 192.168.200.50:5000 usando HTTP simples (sem certificado TLS/HTTPS). Em produção, o padrão seguro exige HTTPS; por isso o aviso de que isso serve apenas para laboratório.
- `"exec-opts"`: ["native.cgroupdriver=systemd"]: define o systemd como o driver de cgroups (mecanismo do Linux que controla limites de CPU, memória e processos). Alinhar esse driver ao do sistema operacional evita conflitos de gerenciamento de recursos, especialmente em ambientes como Swarm ou Kubernetes.


Depois de alterar o arquivo, reinicie o serviço:

```bash
sudo systemctl restart docker
```
como o daemon.json só é lido quando o serviço inicia, qualquer mudança nele exige reiniciar o serviço do Docker para passar a valer.

> Usaremos esse arquivo quando configurarmos o registry privado do laboratório e voltaremos a ele nos módulos de Swarm e de monitorização. O uso de `insecure-registries` é aceitável **apenas em laboratório**.

```bash
vagrant@node01:~$ docker image ls
                                                            i Info →   U  In Use
IMAGE                ID             DISK USAGE   CONTENT SIZE   EXTRA
alpine:latest        f59abe656b69         13MB         3.94MB        
hello-world:latest   1e4c05b897a7       25.9kB         9.49kB    U   
vagrant@node01:~$
```

## Encerrando o laboratório com segurança

```bash
# confirmar o estado
paulo@ubuntu:~/Documents/docker-lab$ vagrant status

[fog][WARNING] Unrecognized arguments: libvirt_ip_command
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
Current machine states:

master                    running (libvirt)
node01                    running (libvirt)
node02                    running (libvirt)
registry                  not created (libvirt)

This environment represents multiple VMs. The VMs are all listed
above with their current state. For more information about a specific
VM, run `vagrant status NAME`.

# desligar as VMs em segurança
paulo@ubuntu:~/Documents/docker-lab$ vagrant halt
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
[fog][WARNING] Unrecognized arguments: libvirt_ip_command
==> registry: Domain is not created. Please run `vagrant up` first.
==> node02: Attempting graceful shutdown of VM...
==> node01: Attempting graceful shutdown of VM...
==> master: Attempting graceful shutdown of VM...
```

> `vagrant destroy -f`   é (opcional) apaga tudo; só use quando quiser recomeçar

---

# Parte 7 - Git: controle de versão

Ao longo do manual vamos escrever muitos arquivos de texto que descrevem infraestrutura: `Dockerfile`, `compose.yaml`, arquivos de stack do Swarm, configurações do Prometheus e, no final, os manifestos do Kubernetes. Todos eles precisam de **histórico**, **revisão** e **compartilhamento**. É para isso que existe o **Git**.

> **Git não é tópico da prova DCA**, mas é pré-requisito prático do curso: o `docker build` aceita uma URL Git como origem do contexto, e o projeto final será versionado em um repositório. Esta parte é um guia de sobrevivência; a referência completa é o livro [Pro Git](https://git-scm.com/book/pt-br/v2).

## O que é o Git

O **Git** é um sistema de **controle de versão distribuído**. Ele registra o histórico de mudanças em um conjunto de arquivos e permite voltar no tempo, comparar versões, trabalhar em linhas paralelas (*branches*) e colaborar com outras pessoas.

**Distribuído** significa que cada cópia do repositório (o *clone*) contém **todo o histórico**. Você trabalha offline e só fala com o servidor para **enviar** ou **receber** commits.

| Termo | O que é |
| ----- | ------- |
| **Repositório** | Pasta de trabalho mais o banco de dados do histórico (diretório oculto `.git`) |
| **Commit** | Fotografia do projeto em um momento, com autor, data e mensagem |
| **Branch** | Linha de desenvolvimento; um ponteiro móvel para um commit (a principal costuma se chamar `main`) |
| **HEAD** | Ponteiro para o commit/branch em que você está agora |
| **Remote** | Repositório hospedado em outro lugar (GitHub, GitLab, servidor próprio). O nome padrão é `origin` |
| **Clone** | Cópia completa de um repositório remoto |

> **Git não é GitHub.** Git é a ferramenta; GitHub, GitLab, Bitbucket e Gitea são serviços que **hospedam** repositórios Git. Os comandos são os mesmos em todos eles.

### As três áreas do Git

Entender o caminho de um arquivo resolve metade das dúvidas:

```text
 Diretório de trabalho        Área de preparação         Repositório local        Repositório remoto
   (working directory)       (staging area / index)        (.git)                   (origin)
 ┌───────────────────┐  add  ┌──────────────────┐ commit ┌───────────────┐ push  ┌───────────────┐
 │ arquivos que você │ ────► │ o que irá no     │ ─────► │ histórico de  │ ────► │ cópia no      │
 │ editar            │       │ próximo commit   │        │ commits       │       │ servidor      │
 └───────────────────┘       └──────────────────┘        └───────────────┘       └───────────────┘
          ▲                                                      │  ▲                     │
          └──────────────────── restore / switch ────────────────┘  └── fetch / pull ─────┘
```

Um arquivo passa por quatro estados: **não rastreado** (*untracked*), **modificado** (*modified*), **preparado** (*staged*) e **commitado** (*committed*). O `git status` mostra em qual deles cada arquivo está.

## Instalando o Git

Verifique primeiro se ele já existe: `git --version`. As versões dos repositórios das distribuições são suficientes para este curso.

**Debian e derivados (Ubuntu):**

```bash
paulo@ubuntu:~/Documents/docker-lab$ sudo apt update 
Hit:1 https://apt.releases.hashicorp.com resolute InRelease
Hit:2 http://security.ubuntu.com/ubuntu resolute-security InRelease          
Hit:3 http://ao.archive.ubuntu.com/ubuntu resolute InRelease                 
Hit:4 http://ao.archive.ubuntu.com/ubuntu resolute-updates InRelease
Hit:5 http://ao.archive.ubuntu.com/ubuntu resolute-backports InRelease
10 packages can be upgraded. Run 'apt list --upgradable' to see them.
```

Instalação o Git

![Devtools](../imagens/vim-git-install.png)


**AlmaLinux, Rocky, RHEL, Fedora:**

```bash
sudo dnf install -y git
```

**Outros sistemas:**

| Sistema | Como instalar |
| ------- | ------------- |
| Windows | Instalador **Git for Windows** em <https://git-scm.com/download/win> (inclui o Git Bash) ou `winget install --id Git.Git -e` |
| macOS | `xcode-select --install` ou `brew install git` |

Confirme:

```bash
paulo@ubuntu:~/Documents/docker-lab$ git --version 
git version 2.53.0
```

> **No laboratório:** o `provision.sh` não instala o Git. Instale-o **no seu computador (host)**, onde ficam os arquivos do laboratório, e, se quiser repetir a sincronização dentro das VMs, também no `master` (`vagrant ssh master`).

## Configuração inicial

O Git guarda a configuração em três níveis, e o mais específico vence: `--system` (todos os usuários), `--global` (seu usuário, em `~/.gitconfig`) e `--local` (somente o repositório atual, em `.git/config`).

Configure uma vez sua identidade, que será gravada em cada commit:

```bash
git config --global user.name "Seu Nome"			# Seu nome de usuário
git config --global user.email "voce@exemplo.com"   # Seu email, de configuração no git
git config --global init.defaultBranch main         # branch inicial dos novos repositórios
git config --global pull.rebase false               # `git pull` = fetch + merge (comportamento explícito)
git config --global core.editor "nano"              # editor usado nas mensagens de commit
```

Para conferir:

```bash
git config --global --list
```

> Se você usa GitHub e quer manter o e-mail privado, use o endereço `...@users.noreply.github.com` exibido nas configurações da sua conta.

## Os comandos do dia a dia

### Criar ou obter um repositório

```bash
git init                         # transforma a pasta atual em um repositório
git init -b main meu-projeto     # cria a pasta já com a branch main
git clone <url>                  # copia um repositório remoto (já configura o remote `origin`)
git clone <url> pasta            # clona em uma pasta com outro nome
```

### O ciclo básico: ver, preparar, commitar

```bash
git status                       # estado dos arquivos (use -s para a versão curta)
git add arquivo.txt              # prepara um arquivo
git add pasta/                   # prepara uma pasta
git add .                        # prepara tudo o que mudou a partir da pasta atual
git commit -m "Mensagem clara no imperativo"
git commit -am "Mensagem"        # prepara arquivos JÁ rastreados e commita (não inclui arquivos novos)
```

Boas mensagens respondem "o que e por quê" em uma linha: `Adiciona healthcheck ao serviço web`, e não `ajustes`.

### Consultar o histórico e as diferenças

```bash
git log                          # histórico completo
git log --oneline --graph --decorate --all   # histórico compacto, com ramos
git show <commit>                # detalhes de um commit
git diff                         # mudanças ainda NÃO preparadas
git diff --staged                # mudanças preparadas (o que irá no próximo commit)
git diff main origin/main        # compara a branch local com a remota
```

### Desfazer e corrigir

```bash
git restore arquivo.txt          # descarta mudanças não preparadas (IRREVERSÍVEL)
git restore --staged arquivo.txt # tira o arquivo da área de preparação, mantendo a edição
git commit --amend -m "Nova mensagem"   # corrige o ÚLTIMO commit (não faça se já enviou)
git revert <commit>              # cria um novo commit que desfaz outro (seguro para histórico já enviado)
git rm arquivo.txt               # remove e prepara a remoção
git mv antigo.txt novo.txt       # renomeia e prepara
```

> `git restore` e `git switch` (próxima seção) são os comandos modernos que dividem as antigas funções do `git checkout`. O `checkout` continua funcionando, mas é mais confuso. Evite `git reset --hard` e `git push --force` até dominar o fluxo: ambos **destroem trabalho**.

### Ramificações (branches)

```bash
git branch                       # lista as branches locais (a atual tem *)
git switch -c feature/compose    # cria uma branch e muda para ela
git switch main                  # volta para a main
git merge feature/compose        # traz as mudanças da branch para a atual
git branch -d feature/compose    # apaga a branch já integrada
```

### Guardar trabalho temporário e marcar versões

```bash
git stash                        # guarda mudanças não commitadas e limpa a pasta
git stash list
git stash pop                    # devolve as mudanças guardadas

git tag -a v1.0 -m "Versão 1.0"  # marca um commit como versão
git tag                          # lista as tags
```

### Ignorando arquivos com `.gitignore`

O arquivo `.gitignore` lista o que o Git **não** deve rastrear: segredos, dependências e arquivos gerados. No nosso laboratório, a pasta `.vagrant/` e a chave SSH opcional não devem ir para o repositório:

```bash
cat > .gitignore <<'EOF'
.vagrant/
key
key.pub
*.log
.env
EOF
```

> **Nunca versione segredos** (senhas, tokens, chaves privadas, `.env`). Se um segredo foi commitado e enviado, considere-o **vazado**: revogue-o e gere outro. Apagá-lo em um commit novo não remove do histórico.

## Sincronizando repositório local e remoto

Existem dois pontos de partida, e ambos terminam no mesmo lugar: um repositório local ligado a um remoto chamado `origin`.

```text
          git push                                   git fetch (baixa)
 local ─────────────────► origin (remoto)    local ◄───────────── origin
                                             git pull = git fetch + git merge
```

### Caminho A: o projeto já existe no remoto (clonar)

```bash
git clone git@github.com:SEU-USUARIO/docker-lab.git
cd docker-lab
```

O `clone` já configura o `origin` e a branch `main` acompanhando `origin/main`.

### Caminho B: o projeto existe só no seu computador (publicar)

Vamos versionar o nosso laboratório. Primeiro, crie o repositório local e o primeiro commit:

```bash
cd ~/docker-lab
git init -b main
```

Crie o `.gitignore` (bloco da seção anterior) e commite:

```bash
git add .
git status                       # confira: .vagrant/ e a chave NÃO devem aparecer
git commit -m "Adiciona laboratório com Vagrant e libvirt"
```

Depois, crie um repositório **vazio** no serviço escolhido (no GitHub: *New repository*, **sem** marcar README, `.gitignore` ou licença, para não haver histórico divergente) e ligue-o ao local:

```bash
git remote add origin git@github.com:SEU-USUARIO/docker-lab.git
git remote -v                    # confirma as URLs de fetch e push
git push -u origin main          # envia e liga main local a origin/main
```

O `-u` (`--set-upstream`) só é necessário na **primeira vez**. Depois dele, bastam `git push` e `git pull`. Para conferir a ligação:

```bash
git branch -vv                   # mostra a branch remota acompanhada e quantos commits à frente/atrás
```

> Se preferir, troque a URL SSH pela HTTPS: `https://github.com/SEU-USUARIO/docker-lab.git`. Para trocar depois: `git remote set-url origin <nova-url>`.

### A rotina de sincronização

O dia a dia com um remoto se resume a este ciclo. **Baixe antes de enviar**, para evitar conflitos:

```bash
git pull                         # 1. traz o que os outros enviaram
# ... edite, git add, git commit ...
git push                         # 2. envia os seus commits
```

| Comando | O que faz |
| ------- | --------- |
| `git fetch` | **Baixa** os commits novos do remoto e atualiza `origin/main`, **sem mexer** nos seus arquivos. É seguro a qualquer hora |
| `git pull` | `fetch` + `merge`: baixa e **integra** à branch atual |
| `git push` | **Envia** seus commits locais ao remoto |
| `git status -sb` | Mostra se você está à frente (`ahead`) ou atrás (`behind`) do remoto |

Uma forma cautelosa de sincronizar é separar os passos e olhar antes de integrar:

```bash
git fetch
git status -sb                   # ex.: ## main...origin/main [behind 1]
git log --oneline main..origin/main    # o que chegou e ainda não está na sua branch
git diff main origin/main        # o que mudou
git merge origin/main            # integra (é o que o `git pull` faria)
```

Para publicar uma branch nova ou uma tag:

```bash
git push -u origin feature/compose     # primeira vez de uma branch nova
git push origin v1.0                   # envia uma tag
git push origin --delete feature/compose   # apaga a branch no remoto
```

### Quando o `push` é rejeitado e quando há conflito

Se alguém enviou commits antes de você, o servidor recusa o seu `push`:

```text
! [rejected]        main -> main (fetch first)
hint: Updates were rejected because the remote contains work that you do not have locally.
```

A solução é **integrar primeiro** (`git pull`) e só então repetir o `git push`. Não use `--force` para "resolver" isso: você apagaria o trabalho dos outros.

Quando as duas pessoas alteraram **a mesma linha**, o `pull` para com um **conflito**:

```text
CONFLICT (content): Merge conflict in README.md
Automatic merge failed; fix conflicts and then commit the result.
```

O arquivo fica marcado assim:

```text
<<<<<<< HEAD
linha escrita por você
=======
linha escrita por outra pessoa
>>>>>>> origin/main
```

Para resolver: edite o arquivo, deixe o texto final correto **e apague as marcas** `<<<<<<<`, `=======` e `>>>>>>>`; depois conclua a integração:

```bash
git status                       # lista os arquivos em conflito (UU)
git add README.md                # marca como resolvido
git commit                       # conclui o merge (a mensagem padrão já vem pronta)
git push
```

Para desistir e voltar ao estado anterior ao `pull`: `git merge --abort`.

### Autenticação: SSH ou HTTPS com token

Para falar com o remoto você precisa provar quem é. Há duas formas comuns:

| Forma | URL do remote | Como autentica |
| ----- | ------------- | -------------- |
| **SSH** | `git@github.com:usuario/repo.git` | Par de chaves: a pública fica na conta, a privada no seu computador |
| **HTTPS** | `https://github.com/usuario/repo.git` | **Token de acesso pessoal** (*personal access token*) no lugar da senha, ou um *credential helper* |

> O GitHub **não aceita mais a senha da conta** para operações Git via HTTPS. Se aparecer `Authentication failed`, é preciso um token ou o SSH.

**Configurando o SSH (recomendado)**

O GitHub recomenda chaves **Ed25519**:

```bash
ssh-keygen -t ed25519 -C "voce@exemplo.com"
```

Aceite o caminho padrão (`~/.ssh/id_ed25519`) e defina uma **senha (passphrase)** para a chave. Em seguida, carregue a chave no agente SSH para não digitar a senha a cada operação:

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
```

Exiba a chave **pública** (nunca a privada, que não tem `.pub`), copie a saída e cadastre-a na sua conta, em *Settings → SSH and GPG keys → New SSH key*:

```bash
cat ~/.ssh/id_ed25519.pub
```

Teste a conexão:

```bash
ssh -T git@github.com
```

Na primeira vez, confirme a impressão digital do servidor digitando `yes`. A resposta esperada é uma saudação com o seu usuário, avisando que o GitHub não fornece shell:

```text
Hi SEU-USUARIO! You've successfully authenticated, but GitHub does not provide shell access.
```

**Usando HTTPS com token**

Gere o token nas configurações da conta (*Developer settings → Personal access tokens*), com o menor escopo possível. No `push`, informe o seu usuário e **cole o token no lugar da senha**. Para não digitá-lo toda vez, use um *credential helper*:

```bash
git config --global credential.helper 'cache --timeout=3600'   # guarda em memória por 1 hora
```

No Windows e no macOS o Git já usa o *Git Credential Manager* e o chaveiro do sistema. Evite `credential.helper store`: ele grava o token em **texto puro** em `~/.git-credentials`.

### Testando a sincronização sem conta em nenhum serviço

Para praticar sem criar conta, use uma pasta como "servidor". Um repositório **bare** (sem diretório de trabalho) é o formato usado por servidores:

```bash
git init --bare ~/remoto.git                 # o "servidor"
cd ~/docker-lab
git remote add origin ~/remoto.git
git push -u origin main

git clone ~/remoto.git ~/clone2              # outra "pessoa" clona
cd ~/clone2
echo "# Laboratório" > README.md
git add README.md && git commit -m "Adiciona README" && git push

cd ~/docker-lab
git pull                                     # o README chega aqui
```

## Resumo de uso rápido

```text
Começar:     git clone <url>      ou      git init + git remote add origin <url>
Trabalhar:   git status → git add → git commit
Sincronizar: git pull (antes)  →  git push (depois)
Ramificar:   git switch -c <nome> → ... → git switch main → git merge <nome>
```

Usaremos esse fluxo nos próximos capítulos: cada `Dockerfile` e `compose.yaml` que escrevermos pode ser commitado no seu repositório do curso.

---

# Solução de problemas

| Sintoma | Causa provável | Solução |
| ------- | -------------- | ------- |
| `vagrant up` trava ou dá *timeout* | Virtualização desativada ou pouca RAM | Revise VT-x/AMD-V na BIOS e feche aplicativos pesados |
| `default network is not active` | Rede padrão da libvirt parada | `virsh net-start default` e `virsh net-autostart default` |
| `Permission denied` ao usar `virsh` ou `virt-manager` | Usuário fora dos grupos `libvirt`/`kvm` | `sudo usermod -aG libvirt,kvm $USER` e novo login |
| `Cannot connect to the Docker daemon` | Serviço parado ou sem permissão no socket | `sudo systemctl start docker` e verifique o grupo `docker` |
| `permission denied ... /var/run/docker.sock` | Usuário fora do grupo `docker` | `sudo usermod -aG docker $USER` e `newgrp docker` |
| `E: Package 'docker-ce' has no installation candidate` | Repositório não configurado | Revise o arquivo `docker.sources` e rode `apt update` |
| Conflito com `podman` no AlmaLinux | Pacotes do RHEL em conflito | `sudo dnf remove -y podman buildah runc` e reinstale |
| Alerta `[fog][WARNING] ...libvirt_ip_command` | Aviso do plugin | Pode ser ignorado |

---

# Resumo do capítulo

- **Virtualização** permite rodar vários sistemas operacionais isolados em um único hardware. Hipervisores **Tipo 1** rodam sobre o hardware; **Tipo 2** rodam como aplicação em um SO.
- **KVM** transforma o kernel Linux em hipervisor; a **libvirt** (`virsh`, `virt-manager`) o gerencia.
- **Containers** são processos isolados por **namespaces**, limitados por **cgroups** e com sistema de arquivos em camadas. Eles **compartilham o kernel do host**.
- A arquitetura do Docker: **CLI → API REST → dockerd → containerd → runc**, com imagens vindas de um **registry**.
- O laboratório é criado com **Vagrant + libvirt**, definido no `Vagrantfile` e no `provision.sh`.
- O Docker Engine é instalado pelo **repositório oficial**; no Debian o serviço sobe sozinho, no AlmaLinux é preciso `systemctl enable --now docker`.
- O grupo `docker` equivale a acesso root.

---

# Questões de revisão (estilo DCA)

**1.** Qual componente do Docker é responsável por efetivamente criar o container usando namespaces e cgroups?

- a) `docker` CLI
- b) `dockerd`
- c) `containerd`
- d) `runc`

**2.** Um container Linux roda no host com kernel `6.1`. Qual kernel o processo dentro do container enxerga?

- a) Um kernel próprio, definido pela imagem
- b) O mesmo kernel do host
- c) Um kernel emulado pelo `dockerd`
- d) O kernel do registry

**3.** Qual recurso do kernel limita o uso de CPU e memória de um container?

- a) namespaces
- b) cgroups
- c) overlay2
- d) seccomp

**4.** Por padrão, o CLI do Docker se comunica com o daemon por meio de:

- a) Porta TCP 2375
- b) Porta TCP 2376 com TLS
- c) Socket Unix `/var/run/docker.sock`
- d) Porta TCP 2377

**5.** Qual é o risco de adicionar um usuário ao grupo `docker`?

- a) Ele poderá apagar imagens do Docker Hub
- b) Ele terá, na prática, acesso root ao host
- c) Ele poderá alterar o kernel
- d) Não há risco

**6.** Em qual arquivo se configuram, por exemplo, `insecure-registries` e o `cgroupdriver` do daemon?

- a) `/etc/docker/config.yml`
- b) `/var/lib/docker/daemon.conf`
- c) `/etc/docker/daemon.json`
- d) `~/.docker/config.json`

**7.** Após instalar o Docker no AlmaLinux, o serviço não está ativo. O que é necessário?

- a) Reinstalar o pacote
- b) `sudo systemctl enable --now docker`
- c) Instalar o `docker.io`
- d) Reiniciar o `libvirtd`

**8.** Qual é o campo do `docker info` que indica o diretório onde o Docker guarda imagens, containers e volumes?

- a) `Storage Driver`
- b) `Docker Root Dir`
- c) `Runtimes`
- d) `Security Options`

<details>
<summary><strong>Gabarito</strong></summary>

1. **d)** `runc` é o runtime de baixo nível (OCI) que cria o container.
2. **b)** Containers compartilham o kernel do host.
3. **b)** cgroups limitam e medem recursos; namespaces isolam a visão do processo.
4. **c)** Socket Unix. As portas 2375/2376 só existem se o daemon for exposto via TCP; 2377 é do Swarm.
5. **b)** O acesso ao daemon permite montar o sistema de arquivos do host em um container.
6. **c)** `/etc/docker/daemon.json`. O `~/.docker/config.json` é do cliente (credenciais de registry).
7. **b)** No RHEL-like o serviço não é habilitado automaticamente.
8. **b)** `Docker Root Dir` (padrão `/var/lib/docker`).

</details>

---

# Exercícios práticos

1. Confirme o suporte à virtualização do seu computador com `grep -E 'vmx|svm' /proc/cpuinfo`.
2. Crie o diretório `~/docker-lab` com o `Vagrantfile` e o `provision.sh` deste capítulo.
3. Baixe as boxes `debian/bookworm64` e `almalinux/8` para o provider `libvirt`.
4. Suba `node01` e `node02` e confirme com `vagrant status` e com o `virt-manager`.
5. Instale o Docker Engine nas duas VMs, cada uma com o método da sua distribuição.
6. Em cada VM, execute `docker version` e `docker info` e anote: versão do servidor, `Storage Driver`, `Cgroup Driver` e `Docker Root Dir`. Houve diferença entre Debian e AlmaLinux?
7. Rode `docker run hello-world` e explique, com suas palavras, os cinco passos que ocorreram.
8. Compare `uname -r` no host (VM) com `docker run --rm alpine uname -r`. O que isso prova?
9. Desafio: rode `docker run --rm alpine ps aux` e depois `ps aux` na VM. Por que as listas são diferentes?
10. Desligue o laboratório com `vagrant halt`.

---

# Cola rápida (cheat sheet)

```bash
# Verificar virtualização
grep -E 'vmx|svm' /proc/cpuinfo

# libvirt
sudo systemctl enable --now libvirtd
virsh list --all
virsh net-start default

# Vagrant
vagrant up node01
vagrant ssh node01
vagrant status
vagrant halt
vagrant destroy -f

# Docker: verificação
docker --version
docker version
docker info
docker run hello-world
docker ps -a
docker images

# Docker: serviço e permissões
sudo systemctl enable --now docker
sudo usermod -aG docker $USER
```

---

# Referências

- Documentação oficial do Docker: <https://docs.docker.com/engine/install/>
- Open Container Initiative: <https://opencontainers.org>
- Vagrant: <https://developer.hashicorp.com/vagrant>
- Catálogo de boxes: <https://portal.cloud.hashicorp.com/vagrant/discover>
- Certificação DCA (Mirantis): <https://training.mirantis.com/certification/dca-certification-exam/>
- Guia de estudo DCA da comunidade: <https://evalle.github.io/DCA>

---

**Próximo capítulo:** Capítulo 02 - Containers: ciclo de vida e comandos essenciais (`run`, `ps`, `exec`, `logs`, `stop`, `rm`, variáveis de ambiente, mapeamento de portas e limites de recursos).
