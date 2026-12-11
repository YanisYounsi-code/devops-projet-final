// =============================================================
//  Jenkinsfile - Projet final Docker & Jenkins (YOUNSI Yanis)
//  Pipeline : Build -> Run -> (Test) -> (Deploy) + nettoyage
// =============================================================
pipeline {

    // ÉTAPE 1 - Agent global : le pipeline s'exécute sur n'importe quel agent disponible (ici, mon PC)
    agent any

    // ÉTAPE 1 - Variables d'environnement
    environment {
        CONTAINER_ID   = ''                                   // ID du conteneur Docker (rempli dans le stage Run)
        DIR_PATH       = "${WORKSPACE}"                       // dossier contenant le Dockerfile (= copie locale du dépôt GitHub faite par Jenkins)
        SUM_PY_PATH    = "${WORKSPACE}\\sum.py"               // chemin du script sum.py sur la machine locale
        TEST_FILE_PATH = "${WORKSPACE}\\test_variables.txt"   // chemin du fichier de tests
        IMAGE_NAME     = 'sum-python'                         // nom de l'image Docker construite
    }

    stages {

        // ÉTAPE 2 - Construction de l'image Docker à partir du Dockerfile
        stage('Build') {
            steps {
                echo "Construction de l'image ${IMAGE_NAME} depuis ${DIR_PATH}"
                echo "Script a embarquer : ${SUM_PY_PATH}"
                bat "docker build -t ${IMAGE_NAME} \"${DIR_PATH}\""
            }
        }

        // ÉTAPE 3 - Démarrage d'un conteneur en arrière-plan et récupération de son ID
        stage('Run') {
            steps {
                script {
                    // -d : conteneur détaché ; le CMD "tail -f /dev/null" le garde allumé
                    // le @ empêche Windows de réafficher la commande : la sortie ne contient que l'ID
                    def output = bat(script: "@docker run -d ${IMAGE_NAME}", returnStdout: true)
                    def lines = output.split('\n')
                    CONTAINER_ID = lines[-1].trim()           // dernière ligne = ID du conteneur
                    echo "Conteneur demarre avec l'ID : ${CONTAINER_ID}"
                }
            }
        }
    }

    // ÉTAPE 5 - Nettoyage : toujours exécuté, que le pipeline réussisse ou échoue
    post {
        always {
            script {
                if (CONTAINER_ID) {                           // seulement si un conteneur a bien été créé
                    echo "Arret et suppression du conteneur ${CONTAINER_ID}"
                    bat "docker stop ${CONTAINER_ID}"
                    bat "docker rm ${CONTAINER_ID}"
                } else {
                    echo "Aucun conteneur a nettoyer"
                }
            }
        }
    }
}
