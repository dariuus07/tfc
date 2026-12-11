# Detección de amenazas en AWS con Wazuh y recomendaciones asistidas por IA local

Este es mi proyecto intermodular del ciclo de Administración de Sistemas Informáticos
en Red (ASIR). La idea es montar con Terraform, sobre AWS, un sistema que detecte
ataques contra los servidores de una pyme y que, cuando pase algo grave, me avise
explicándomelo en lenguaje normal y proponiendo qué hacer.

Parto de un problema concreto: herramientas como Wazuh detectan ataques, pero sus
alertas son muy técnicas y una pyme normalmente no tiene un analista de seguridad para
interpretarlas. En vez de mandar esos datos a un servicio externo o a una IA en la nube,
aquí la explicación la genera un modelo de lenguaje que corre en el propio servidor (con
Ollama), así la información no sale de la empresa. El aviso llega al móvil del
administrador por Telegram.

Todo se despliega con Terraform para poder repetirlo en otra cuenta de AWS cambiando solo
unas variables, y con la seguridad cuidada desde el principio: mínimo privilegio, cifrado
y las credenciales fuera del código.

## Estado

Tengo escritas las fases 1 y 2: la red con sus grupos de seguridad y el servidor de
análisis, que al arrancar instala solo Wazuh y Ollama. Lo siguiente es desplegarlo entero
para probarlo antes de seguir con la fase 3.

## Fases

1. Red y seguridad perimetral: la VPC, la subred, las rutas y los grupos de seguridad con
   mínimo privilegio. Hecha.
2. Servidor de análisis: la instancia EC2 con Wazuh y el modelo local, las credenciales en
   Parameter Store, IMDSv2 y permisos IAM mínimos. Escrita, me falta probarla desplegada.
3. Conexión y detección: el agente de Wazuh en los servidores vigilados y las reglas de
   detección de ataques web.
4. Aviso inteligente: juntar la alerta con la respuesta del modelo local y mandarla por
   Telegram, agrupando las alertas repetidas.
5. Banco de pruebas: lanzar ataques web de prueba y tráfico legítimo para medir cuánto
   detecta, los falsos positivos y comparar modelos.
6. Extras y documentación: validación automática, respuesta activa y una guía para
   desplegarlo.

## Tecnologías

AWS (EC2, VPC, IAM, Systems Manager Parameter Store), Terraform, Wazuh, Ollama
(probando TinyLlama y Llama 3.2 para comparar), Docker con OWASP Juice Shop para las
pruebas, Python y Bash para los scripts, y la API de bots de Telegram para los avisos.

## Estructura

    terraform/          la infraestructura
    scripts/manager/    instalación de Wazuh y Ollama en el manager

Iré añadiendo carpetas para los scripts y la documentación según vaya avanzando.

## Uso

Hace falta Terraform 1.11 o superior, el AWS CLI con credenciales y el plugin de Session
Manager. A las máquinas no se entra por SSH, todo va por Session Manager.

    cd terraform
    cp terraform.tfvars.example terraform.tfvars    # opcional, todo tiene valor por defecto
    terraform init
    terraform apply

Terraform crea los parámetros de Telegram con un valor de relleno. Los de verdad los pongo
yo a mano, así no pasan por Terraform ni por git:

    aws ssm put-parameter --name /tfc/telegram/bot_token --type SecureString --overwrite --value 'TOKEN'
    aws ssm put-parameter --name /tfc/telegram/chat_id --type SecureString --overwrite --value 'CHAT_ID'

El manager tarda unos 15 o 20 minutos en instalarlo todo después de arrancar. Para seguir
la instalación:

    aws ssm start-session --target "$(terraform output -raw manager_instance_id)"
    sudo tail -f /var/log/tfc-install.log

La contraseña del usuario admin del dashboard se queda dentro del manager:

    sudo tar -O -xf /root/tfc/wazuh-install-files.tar wazuh-install-files/wazuh-passwords.txt | grep -A1 "indexer_username: 'admin'"

El dashboard no está abierto a internet, lo abro con un túnel desde mi ordenador y entro
en https://localhost:8443 (el certificado es autofirmado y el navegador avisa):

    aws ssm start-session --target "$(terraform output -raw manager_instance_id)" \
      --document-name AWS-StartPortForwardingSession \
      --parameters '{"portNumber":["443"],"localPortNumber":["8443"]}'

Al terminar las pruebas, `terraform destroy` para no dejar nada encendido y no gastar.

## Autor

Darius Costea Mihail. ASIR, modalidad virtual. Curso 2026-2027.
Tutora del proyecto: Simona Ionescu.

## Licencia

MIT. Ver el fichero LICENSE.
