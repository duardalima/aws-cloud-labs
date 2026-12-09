# Introdução ao Amazon EC2: iniciando e gerenciando uma instância na AWS

Este laboratório apresenta uma visão geral básica de como executar, redimensionar, gerenciar e monitorar uma instância do Amazon EC2.

O Amazon Elastic Compute Cloud (Amazon EC2) é um serviço da web que fornece capacidade computacional redimensionável na nuvem. Ele foi projetado para facilitar a computação em nuvem na escala da web para os desenvolvedores.

A interface de serviço da web simples do Amazon EC2 permite que você obtenha e configure capacidade com o mínimo de esforço. Ela oferece um controle completo de seus recursos de computação e permite a execução no ambiente de computação comprovado da Amazon. O Amazon EC2 reduz o tempo necessário para obter e inicializar novas instâncias do servidor em minutos, permitindo o rápido escalonamento da capacidade para mais ou para menos, de acordo com a evolução dos requisitos de computação.

O Amazon EC2 altera a economia da computação, permitindo que você pague somente pela capacidade que realmente utiliza. O Amazon EC2 oferece aos desenvolvedores as ferramentas para criar aplicações resistentes a falhas e isolá-los de situações de falha comuns.

## Objetivos do Laboratório

* Iniciar um servidor web com proteção contra encerramento ativada
* Monitorar sua instância do EC2
* Modificar o grupo de segurança que seu servidor web está usando para permitir acesso HTTP
* Redimensionar sua instância do Amazon EC2 de acordo com a necessidade
* Testar a proteção contra encerramento
* Terminar a instância do EC2

## Passo a Passo da Implementação 

### Task 1: Iniciando a instância do EC2

Nesta tarefa, você iniciará uma instância do Amazon EC2 com proteção contra encerramento. A proteção contra encerramento impede que você encerre acidentalmente uma instância do EC2. Você implantará sua instância com um script de dados do usuário que permitirá implantar um servidor web simples.

1. No Console de Gerenciamento da AWS, no menu **Serviços**, selecione **EC2**.
2. No painel de navegação à esquerda, selecione **Painel do EC2** para garantir que você esteja na página do painel.
3. Clique em **Executar instância** e selecione **Executar instância**.

#### Etapa 1: Nomear sua instância do EC2
Quando você nomear sua instância, a AWS criará um par de chave-valor. A chave desse par é **Nome**, e o valor é o nome que você inseriu para sua instância do EC2.
* No painel **Name and tags (Nome e tags)**, na caixa de texto **Name (Nome)**, digite `Web Server`.

#### Etapa 2: Selecionar uma imagem de máquina da Amazon (AMI)
Uma AMI fornece as informações necessárias para iniciar uma instância, que é um servidor virtual na nuvem. Uma AMI inclui o modelo para o volume-raiz da instância, permissões de execução e um mapeamento de dispositivos de blocos. O menu **Quick Start (Início rápido)** contém as AMIs mais usadas.
* Localize o painel **Selecione uma imagem da aplicação ou do sistema operacional (Imagem de máquina da Amazon)**.
* Em **Imagem de máquina da Amazon (AMI)**, observe que a imagem `Amazon Linux 2023` está selecionada por padrão. Mantenha essa configuração.

#### Etapa 3: Selecionar um tipo de instância
O Amazon EC2 fornece uma ampla seleção de tipos de instância otimizados para se adequarem a diferentes casos de uso. Os tipos de instâncias consistem em várias combinações de CPU, memória, armazenamento e capacidade de redes, oferecendo flexibilidade de escolha para as suas aplicações.
* No menu suspenso, selecione `t3.micro`. Esse tipo de instância tem duas CPUs virtuais e 1 GiB de memória.

#### Etapa 4: Configurar um par de chaves
O Amazon EC2 usa criptografia de chave pública para criptografar e descriptografar as informações de login. Para fazer login em sua instância, você deve criar um par de chaves, especificar o nome dele ao iniciar a instância e inserir a chave privada ao se conectar à instância. Neste laboratório, você não fará login em sua instância e, portanto, não precisará de um par de chaves.
* Em **Key pair (login) (Nome do par de chaves [login])**, selecione **Proceed without a key pair (Not recommended) (Prosseguir sem um par de chaves [não recomendado])**.

#### Etapa 5: Definir as configurações de rede
Você usará esse painel para definir as configurações de rede. A VPC indica em qual nuvem privada virtual (VPC) você deseja iniciar a instância.
1. No painel **Configurações de rede**, selecione **Editar**.
2. Em **VPC- required (VPC: obrigatório)**, selecione `Lab VPC` (VPC do laboratório).
3. Ainda no painel **Network settings (Configurações de rede)**, configure o grupo de segurança da seguinte forma:
   - **Nome do grupo de segurança:** `Web Server security group`
   - **Descrição:** `Security group for my web server`
4. Um grupo de segurança atua como um firewall virtual que controla o tráfego para uma ou mais instâncias. Ao iniciar uma instância, você pode associar um ou mais grupos de segurança a ela.
5. Em **Regras do grupo de segurança de entrada**, selecione **Remover**.

#### Etapa 6: Adicionar armazenamento
O Amazon EC2 armazena dados em um disco virtual anexado à rede chamado Amazon Elastic Block Store (Amazon EBS). Você iniciará a instância do EC2 usando um volume de disco padrão de 8 GiB. Esse é seu volume-raiz (também conhecido como volume de inicialização).
* No painel **Configure storage (Configurar armazenamento)**, mantenha a configuração padrão de armazenamento.

#### Etapa 7: Configurar detalhes avançados
1. Expanda o painel **Advanced details (Detalhes avançados)**.
2. Selecione o menu suspenso para **Termination protection (Proteção contra encerramento)** e, depois, selecione **Enable (Habilitar)**.
3. Ao iniciar uma instância no Amazon EC2, você tem a opção de passar dados do usuário para a instância. Esses comandos podem ser usados para executar tarefas de configuração automatizadas comuns. Copie os comandos a seguir e cole-os no campo **User data (Dados do usuário)**:

```bash
#!/bin/bash
yum -y install httpd
systemctl enable httpd
systemctl start httpd
echo '<html><h1>Hello From Your Web Server!</h1></html>' > /var/www/html/index.html
```

#### Etapa 8: Iniciar uma instância do EC2

Agora que você configurou sua instância do EC2, é hora de iniciá-la.

1. No painel direito, selecione **Executar instância**.
2. Selecione **Visualizar todas as instâncias**.
   * A instância aparece em um estado **Pendente**, o que significa que ela está sendo iniciada. Depois, o estado muda para **Em execução**. A instância recebe um nome DNS público, que você pode usar para contatar a instância pela Internet.
3. Marque a caixa ao lado do seu `Web Server`. A guia **Details (Detalhes)** exibe informações detalhadas sobre sua instância.
   * Para visualizar mais informações na guia **Details**, arraste o divisor da janela para cima.
4. Analise as informações exibidas nas guias **Details**, **Security (Segurança)** e **Networking (Rede)**.
5. Aguarde até que a instância exiba:
   * **Estado da instância:** `Em execução`
   * **Verificações de status:** `2/2 verificações aprovadas`
   > **OBSERVAÇÃO:** Atualize a página se necessário.

---

### Task 2: Monitorar a instância

O monitoramento é uma parte importante da manutenção da confiabilidade, disponibilidade e do desempenho das instâncias do Amazon Elastic Compute Cloud (Amazon EC2) e das soluções da AWS.

1. Selecione a instância marcando a caixa de seleção ao lado dela e navegue até o final da tela para a guia **Status checks (Verificações de status)**.
   * Com o monitoramento de status de instâncias, você pode determinar rapidamente se o Amazon EC2 detectou problemas que podem impedir suas instâncias de executar aplicações. O Amazon EC2 realiza verificações automáticas em cada instância em execução para identificar problemas de hardware e software.
2. Observe que as verificações **System reachability (Acessibilidade do sistema)** e **Instance reachability (Acessibilidade de instâncias)** foram aprovadas.
3. Selecione a guia **Monitoring (Monitoramento)**.
   * Essa guia exibe as métricas do Amazon CloudWatch para sua instância. Atualmente não há muitas métricas a serem exibidas, porque a instância foi iniciada recentemente.
   * Você pode selecionar um grafo para ver uma visualização expandida.
   * O Amazon EC2 envia métricas ao Amazon CloudWatch referentes às suas instâncias. Por padrão, o monitoramento básico (cinco minutos) está ativado. Você pode ativar o monitoramento detalhado (um minuto).
4. No menu **Ações**, selecione **Monitorar e solucionar problemas** > **Get Instance Screenshot (Obter captura de tela da instância)**.
   * Isso mostra como seria seu console de instância Amazon EC2 se uma tela estivesse associada a ele.

   ![Ícone](instance_screenshot.png)