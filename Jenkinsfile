// Projet final DevOps - pipeline Jenkins pour le script sum.py
// Yanis Younsi - M1 ECE

pipeline {
    agent any   // pas d'agent particulier, ça tourne sur mon PC

    environment {
        // l'ID du conteneur sera récupéré au moment du Run
        CONTAINER_ID = ''

        // Jenkins clone le repo dans son workspace, donc je pars de là pour les chemins
        DIR_PATH = "${WORKSPACE}"
        SUM_PY_PATH = "${WORKSPACE}\\sum.py"
        TEST_FILE_PATH = "${WORKSPACE}\\test_variables.txt"

        IMAGE_NAME = 'sum-python'
    }

    stages {

        stage('Build') {
            steps {
                echo "Build de l'image ${IMAGE_NAME} (dossier : ${DIR_PATH})"
                echo "Fichier sum.py utilise : ${SUM_PY_PATH}"
                bat "docker build -t ${IMAGE_NAME} \"${DIR_PATH}\""
            }
        }

        stage('Run') {
            steps {
                script {
                    // je lance le conteneur en fond, il reste allumé grâce au tail -f du Dockerfile
                    // le @ sert à ne pas afficher la commande, comme ça il ne reste que l'ID dans la sortie
                    def output = bat(script: "@docker run -d ${IMAGE_NAME}", returnStdout: true)
                    def lines = output.split('\n')
                    CONTAINER_ID = lines[-1].trim()
                    echo "Conteneur lance : ${CONTAINER_ID}"
                }
            }
        }

        stage('Test') {
            steps {
                script {
                    // une ligne du fichier = nombre1 nombre2 resultat_attendu
                    def testLines = readFile(TEST_FILE_PATH).split('\n')
                    def ok = 0

                    for (line in testLines) {
                        // au cas où il y aurait une ligne vide à la fin du fichier
                        if (line.trim().isEmpty()) {
                            continue
                        }

                        def vars = line.trim().split(' ')
                        def arg1 = vars[0]
                        def arg2 = vars[1]
                        def expectedSum = vars[2].toFloat()

                        // on exécute sum.py directement dans le conteneur qui tourne déjà
                        def output = bat(script: "@docker exec ${CONTAINER_ID} python /app/sum.py ${arg1} ${arg2}", returnStdout: true)
                        def affiche = output.split('\n')[-1].trim()
                        def result = affiche.toFloat()

                        if (result == expectedSum) {
                            ok++
                            echo "OK -> ${arg1} + ${arg2} = ${affiche} (on attendait ${expectedSum})"
                        } else {
                            error "Echec -> ${arg1} + ${arg2} donne ${affiche} mais on attendait ${expectedSum}"
                        }
                    }

                    echo "Tous les tests sont passes (${ok} au total)"
                }
            }
        }
    }

    post {
        // ce bloc s'exécute à chaque fois, même si un stage plante
        always {
            script {
                if (CONTAINER_ID) {
                    echo "On arrete et on supprime le conteneur ${CONTAINER_ID}"
                    bat "docker stop ${CONTAINER_ID}"
                    bat "docker rm ${CONTAINER_ID}"
                } else {
                    echo "Pas de conteneur lance, rien a nettoyer"
                }
            }
        }
    }
}
