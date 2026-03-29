# ====================================================
# ゼロから作るDeepLearning 学習環境
# Base Image: Python 3.11 (slim)
# ====================================================
FROM python:3.11-slim

# ---------------------------------------------------
# メタデータ
# ---------------------------------------------------
LABEL maintainer="DeepLearning Study"
LABEL description="ゼロから作るDeepLearning 学習用Dockerイメージ"

# ---------------------------------------------------
# システム依存パッケージのインストール
# matplotlibのGUIバックエンドにはtk/libfreetype等が必要
# ---------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libfreetype6-dev \
    libpng-dev \
    pkg-config \
    python3-tk \
    curl \
    git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------
# 作業ディレクトリ
# ---------------------------------------------------
WORKDIR /workspace

# ---------------------------------------------------
# Pythonライブラリのインストール
# requirements.txt が存在する場合はそちらを優先
# ---------------------------------------------------
COPY requirements.txt* ./

RUN pip install --no-cache-dir --upgrade pip && \
    if [ -f requirements.txt ]; then \
        pip install --no-cache-dir -r requirements.txt; \
    else \
        pip install --no-cache-dir \
            numpy \
            matplotlib \
            Pillow \
            scipy \
            jupyter \
            jupyterlab; \
    fi

# ---------------------------------------------------
# matplotlibをGUIなし(Agg)で動作させる設定
# コンテナ内ではディスプレイがないため
# ---------------------------------------------------
ENV MPLBACKEND=Agg

# ---------------------------------------------------
# プロジェクトファイルをコピー
# ---------------------------------------------------
COPY . .

# ---------------------------------------------------
# JupyterLab のデフォルト起動
# ポート 8888 を公開
# ---------------------------------------------------
EXPOSE 8888

CMD ["jupyter", "lab", \
     "--ip=0.0.0.0", \
     "--port=8888", \
     "--no-browser", \
     "--allow-root", \
     "--NotebookApp.token=''", \
     "--NotebookApp.password=''"]
