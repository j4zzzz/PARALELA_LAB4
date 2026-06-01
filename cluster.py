import boto3
import json
import time

REGION_AWS = 'us-east-1'
CLAVE_SSH = 'vockey'

# Roles requeridos para cuentas de AWS Academy / Vocareum
ROL_JOB_FLOW = 'LabInstanceProfile'
ROL_SERVICIO = 'LabRole'

# Nuevo nombre de bucket personalizado
BUCKET_S3 = 'lab04-hadoop'

def desplegar_cluster_emr():
    print(">>> Iniciando el aprovisionamiento del clúster EMR...")
    cliente_emr = boto3.client('emr', region_name=REGION_AWS)

    try:
        # Configuración y lanzamiento del clúster
        respuesta = cliente_emr.run_job_flow(
            Name='Cluster-BigData-Jazmin',
            ReleaseLabel='emr-6.15.0',
            LogUri=f's3://{BUCKET_S3}/logs-emr/',
            Applications=[
                {'Name': 'Hadoop'},
                {'Name': 'Hive'}
            ],
            Instances={
                'InstanceGroups': [
                    {
                        'Name': 'Nodo Principal (Master)',
                        'Market': 'ON_DEMAND',
                        'InstanceRole': 'MASTER',
                        'InstanceType': 'm4.large',
                        'InstanceCount': 1,
                    },
                    {
                        'Name': 'Nodos de Trabajo (Core)',
                        'Market': 'ON_DEMAND',
                        'InstanceRole': 'CORE',
                        'InstanceType': 'm4.large',
                        'InstanceCount': 5,
                    }
                ],
                'Ec2KeyName': CLAVE_SSH,
                'KeepJobFlowAliveWhenNoSteps': True,
                'TerminationProtected': False,
            },
            VisibleToAllUsers=True,
            JobFlowRole=ROL_JOB_FLOW,
            ServiceRole=ROL_SERVICIO,
        )

        id_cluster = respuesta['JobFlowId']
        print(f"[*] Clúster en creación. ID del JobFlow asignado: {id_cluster}")
        print("[*] Monitoreando la asignación de direcciones IP en AWS...")

        info_red = {'nodo_master': {}, 'nodos_core': []}
        
        # Ciclo de espera hasta que las instancias tengan IP pública
        while True:
            resp_master = cliente_emr.list_instances(ClusterId=id_cluster, InstanceGroupTypes=['MASTER'])
            resp_core = cliente_emr.list_instances(ClusterId=id_cluster, InstanceGroupTypes=['CORE'])
            
            instancias_master = resp_master.get('Instances', [])
            instancias_core = resp_core.get('Instances', [])
            
            # Extraer solo las instancias que ya cuentan con IP
            master_con_ip = [inst for inst in instancias_master if inst.get('PublicIpAddress')]
            core_con_ip = [inst for inst in instancias_core if inst.get('PublicIpAddress')]
            
            # Verificar si ya están listos 1 Master y 5 Cores
            if len(master_con_ip) == 1 and len(core_con_ip) == 5:
                print("\n[+] Asignación de red completada.\n")
                
                # Procesar nodo Master
                master = master_con_ip[0]
                info_red['nodo_master'] = {
                    'id_instancia': master.get('Ec2InstanceId'),
                    'ip_publica': master.get('PublicIpAddress'),
                    'ip_privada': master.get('PrivateIpAddress')
                }
                print(f"-> MASTER | IP Pública: {info_red['nodo_master']['ip_publica']} | IP Privada: {info_red['nodo_master']['ip_privada']}")
                
                # Procesar nodos Core
                for indice, core in enumerate(core_con_ip):
                    datos_core = {
                        'id_instancia': core.get('Ec2InstanceId'),
                        'ip_publica': core.get('PublicIpAddress'),
                        'ip_privada': core.get('PrivateIpAddress')
                    }
                    info_red['nodos_core'].append(datos_core)
                    print(f"-> CORE {indice+1} | IP Pública: {datos_core['ip_publica']} | IP Privada: {datos_core['ip_privada']}")
                
                break
            else:
                # Indicador de carga
                print("*", end="", flush=True)
                time.sleep(15)

        # Volcar los datos a un archivo JSON con un nombre diferente
        archivo_salida = 'red_cluster_jazmin.json'
        with open(archivo_salida, 'w') as archivo:
            json.dump(info_red, archivo, indent=4)
            
        print(f"\n[+] Proceso finalizado. Detalles guardados exitosamente en '{archivo_salida}'.")

    except Exception as error:
        print(f"\n[!] Se produjo un fallo en la ejecución del script: {error}")

if __name__ == '__main__':
    desplegar_cluster_emr()
