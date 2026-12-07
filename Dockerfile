# The light environment. Enough for everything except the AI parts.
FROM python:3.12-slim AS base

# Tools needed for linking when running `mojo build`
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

# Pin the Mojo version so everyone gets the same results.
# When upgrading, change this line and the one in .github/workflows/ci.yml.
RUN pip install --no-cache-dir mojo==1.2.0

# Tells tools/oboro.py which container this is.
ENV OBORO_CONTAINER=mojo
WORKDIR /workspace
CMD ["bash"]

# The same, plus the Python libraries for the AI parts (oboro_ai).
FROM base AS ai
COPY requirements-ai.txt /tmp/
RUN pip install --no-cache-dir -r /tmp/requirements-ai.txt
ENV OBORO_CONTAINER=ai

# The light one, plus Raylib and a Japanese font for drawing (oboro_screen).
# xvfb is a pretend display, so the tests can run without opening a window.
FROM base AS screen
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libx11-6 libxrandr2 libxinerama1 libxi6 libxcursor1 \
        libgl1 libgl1-mesa-dri libglx-mesa0 \
        fonts-ipaexfont-gothic xvfb xauth \
    && rm -rf /var/lib/apt/lists/*
COPY tools/install_raylib.py /tmp/
RUN python /tmp/install_raylib.py && ldconfig
ENV OBORO_CONTAINER=screen
