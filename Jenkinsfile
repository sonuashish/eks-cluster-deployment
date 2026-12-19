pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 60, unit: 'MINUTES')
    }

    parameters {
        choice(
            name: 'ACTION',
            choices: ['apply', 'destroy'],
            description: 'Choose whether to create/update or destroy EKS infrastructure'
        )
    }

    environment {
        AWS_REGION = 'ap-south-1'
        TF_IN_AUTOMATION = 'true'
        TF_INPUT = 'false'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/sonuashish/eks-cluster-deployment.git'
            }
        }

        stage('Terraform Version') {
            steps {
                sh '''
                    terraform version
                    aws sts get-caller-identity
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init -reconfigure'
            }
        }

        stage('Terraform Format and Validate') {
            steps {
                sh '''
                    terraform fmt -check -recursive
                    terraform validate
                '''
            }
        }

        stage('Terraform Plan') {
            steps {
                script {
                    if (params.ACTION == 'apply') {
                        sh 'terraform plan -out=tfplan'
                    } else {
                        sh 'terraform plan -destroy -out=tfplan'
                    }
                }
            }
        }

        stage('Approval') {
            steps {
                script {
                    if (params.ACTION == 'destroy') {
                        input(
                            message: 'You are about to destroy the EKS cluster and node group. Continue?',
                            ok: 'Confirm Destroy'
                        )
                    } else {
                        input(
                            message: 'Review the Terraform plan. Approve EKS infrastructure deployment?',
                            ok: 'Approve Apply'
                        )
                    }
                }
            }
        }

        stage('Terraform Apply') {
            when {
                expression {
                    params.ACTION == 'apply'
                }
            }
            steps {
                sh 'terraform apply -input=false tfplan'
            }
        }

        stage('Terraform Destroy') {
            when {
                expression {
                    params.ACTION == 'destroy'
                }
            }
            steps {
                sh 'terraform apply -input=false tfplan'
            }
        }
    }

    post {
        success {
            echo 'Terraform operation completed successfully.'
        }

        failure {
            echo 'Terraform operation failed. Review the Jenkins console output.'
        }

        always {
            cleanWs()
        }
    }
}