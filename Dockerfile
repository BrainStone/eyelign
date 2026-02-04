FROM python:3.14-slim-trixie

RUN apt-get -y update \
    && apt-get install -y --fix-missing \
    build-essential \
    cmake \
    gfortran \
    git \
    wget \
    curl \
    graphicsmagick \
    libgraphicsmagick1-dev \
    libopenblas-dev \
    libblas-dev \
    libavcodec-dev \
    libavformat-dev \
    libgtk2.0-dev \
    libjpeg-dev \
    liblapack-dev \
    libswscale-dev \
    pkg-config \
    python3-dev \
    python3-numpy \
    zip \
    && apt-get clean && rm -rf /tmp/* /var/tmp/*

ENV SETUPTOOLS_USE_DISTUTILS=local
RUN python3 -m pip install --upgrade pip 'setuptools<81' wheel

RUN cd ~ && \
    mkdir -p dlib && \
    git clone -b 'v19.24.9' --single-branch https://github.com/davisking/dlib.git dlib/ && \
    cd  dlib/ && \
    python3 setup.py install

WORKDIR /app

COPY Pipfile Pipfile.lock ./
RUN pip install pipenv && pipenv install --system --deploy --ignore-pipfile

COPY ./eyelign ./

ENV EYELIGN_INPUT_DIR=/input
ENV EYELIGN_OUTPUT_DIR=/output

ENTRYPOINT [ "python3", "main.py" ]
