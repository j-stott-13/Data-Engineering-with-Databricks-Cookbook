
# ----------------------------------------------------------------------------------------------------------------------
# Variables
# ----------------------------------------------------------------------------------------------------------------------
$BUILD_DATE = (Get-Date -Format "yyyy-MM-dd")
$SPARK_VERSION = "3.4.1"
$HADOOP_VERSION = "3"
$DELTA_SPARK_VERSION = "2.4.0"
$DELTALAKE_VERSION = "0.10.0"
$JUPYTERLAB_VERSION = "4.0.2"
$PANDAS_VERSION = "2.0.1"
$DELTA_PACKAGE_VERSION = "delta-core_2.12:2.4.0"
$SPARK_VERSION_MAJOR = $SPARK_VERSION.Substring(0,1)
$SPARK_XML_PACKAGE_VERSION = "spark-xml_2.12:0.16.0"
$SPARKSQL_MAGIC_VERSION = "0.0.3"
$KAFKA_PYTHON_VERSION = "2.0.2"

# ----------------------------------------------------------------------------------------------------------------------
# Functions
# ----------------------------------------------------------------------------------------------------------------------

function Clean-Containers {
    Write-Host "🧹 Cleaning up containers..."
    docker ps -a --filter "name=jupyterlab" -q | ForEach-Object { docker stop $_; docker rm $_ }
    docker ps -a --filter "name=spark-worker" -q | ForEach-Object { docker stop $_; docker rm $_ }
    docker ps -a --filter "name=spark-master" -q | ForEach-Object { docker stop $_; docker rm $_ }
    docker ps -a --filter "name=spark-base" -q | ForEach-Object { docker stop $_; docker rm $_ }
    docker ps -a --filter "name=base" -q | ForEach-Object { docker stop $_; docker rm $_ }
}

function Clean-Images {
    Write-Host "🧼 Removing old Docker images..."
    docker images "jupyterlab" -q | ForEach-Object { docker rmi -f $_ }
    docker images "spark-worker" -q | ForEach-Object { docker rmi -f $_ }
    docker images "spark-master" -q | ForEach-Object { docker rmi -f $_ }
    docker images "spark-base" -q | ForEach-Object { docker rmi -f $_ }
    docker images "base" -q | ForEach-Object { docker rmi -f $_ }
}

function Clean-Volume {
    Write-Host "🧯 Removing Docker volume..."
    docker volume rm distributed-file-system -f
}

function Build-Images {
    Write-Host "🚀 Building Docker images..."

    docker build `
      --build-arg build_date=$BUILD_DATE `
      --build-arg delta_spark_version=$DELTA_SPARK_VERSION `
      --build-arg deltalake_version=$DELTALAKE_VERSION `
      --build-arg pandas_version=$PANDAS_VERSION `
      -f "docker/base/Dockerfile" `
      -t base:latest .

    docker build `
      --build-arg build_date=$BUILD_DATE `
      --build-arg delta_spark_version=$DELTA_SPARK_VERSION `
      --build-arg deltalake_version=$DELTALAKE_VERSION `
      --build-arg pandas_version=$PANDAS_VERSION `
      --build-arg spark_version=$SPARK_VERSION `
      --build-arg hadoop_version=$HADOOP_VERSION `
      --build-arg delta_package_version=$DELTA_PACKAGE_VERSION `
      --build-arg spark_xml_package_version=$SPARK_XML_PACKAGE_VERSION `
      -f "docker/spark-base/Dockerfile" `
      -t spark-base:$SPARK_VERSION .

    docker build `
      --build-arg build_date=$BUILD_DATE `
      --build-arg spark_version=$SPARK_VERSION `
      -f "docker/spark-master/Dockerfile" `
      -t spark-master:$SPARK_VERSION .

    docker build `
      --build-arg build_date=$BUILD_DATE `
      --build-arg spark_version=$SPARK_VERSION `
      -f "docker/spark-worker/Dockerfile" `
      -t spark-worker:$SPARK_VERSION .

    docker build `
      --build-arg build_date=$BUILD_DATE `
      --build-arg delta_spark_version=$DELTA_SPARK_VERSION `
      --build-arg deltalake_version=$DELTALAKE_VERSION `
      --build-arg pandas_version=$PANDAS_VERSION `
      --build-arg spark_version=$SPARK_VERSION `
      --build-arg jupyterlab_version=$JUPYTERLAB_VERSION `
      --build-arg sparksql_magic_version=$SPARKSQL_MAGIC_VERSION `
      --build-arg kafka_python_version=$KAFKA_PYTHON_VERSION `
      -f "docker/jupyterlab/Dockerfile" `
      -t jupyterlab:$JUPYTERLAB_VERSION-spark-$SPARK_VERSION .
}

# ----------------------------------------------------------------------------------------------------------------------
# Main
# ----------------------------------------------------------------------------------------------------------------------

Write-Host " Starting build process for Apache Spark cluster..." -ForegroundColor Cyan 

Clean-Containers
Clean-Images
Clean-Volume
Build-Images

Write-Host " Build process completed successfully!" -ForegroundColor Green 
