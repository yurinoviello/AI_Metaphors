FROM pytorch/pytorch:2.7.1-cuda11.8-cudnn9-runtime

ARG PORT=8898
ENV PORT=${PORT}

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    build-essential \
    git \
    libpango1.0-dev \
    portaudio19-dev \
    nvidia-cuda-toolkit \
    sox \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

RUN python -m pip install "pip @ https://files.pythonhosted.org/packages/3f/06/3e4420302363fbb71be3c7f35ce042f54bfca330e3e66b3a2e3c4cca579f/pip-26.2.2-py3-none-any.whl#sha256=fd7f4dfa8190e014013b9f08f3e973f4e4c26ffd179a204895533a7254813a70" "setuptools<81" wheel

COPY constraints.txt ./
RUN python -m pip install --retries 3 --no-cache-dir --no-build-isolation openai-whisper==20230314 -c constraints.txt

COPY requirements.txt ./
RUN python -m pip install --retries 3 --no-cache-dir --compile -r requirements.txt -c constraints.txt
RUN python -m pip install --no-cache-dir "certifi>=2026.10.19"

ENV NLTK_DATA=/usr/share/nltk_data
ENV PYTHONPATH=/app

RUN mkdir -p $NLTK_DATA && chmod -R 777 $NLTK_DATA
RUN mkdir -p /app/animations
RUN mkdir /.cache && chmod -R 777 /.cache
RUN mkdir /.triton && chmod -R 777 /.triton
RUN mkdir /.local && chmod -R 777 /.local
RUN python -m nltk.downloader -d $NLTK_DATA averaged_perceptron_tagger_eng
RUN python -m nltk.downloader -d $NLTK_DATA averaged_perceptron_tagger
RUN python -m nltk.downloader -d $NLTK_DATA cmudict

COPY . .
RUN chmod -R 777 /app

EXPOSE ${PORT}

COPY --chown=1001:1001 entrypoint.sh /app/entrypoint.sh
RUN chmod +x /app/entrypoint.sh

ENTRYPOINT ["/app/entrypoint.sh"]
