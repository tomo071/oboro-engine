FROM python:3.12-slim

# Tools needed for linking when running `mojo build`
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential \
    && rm -rf /var/lib/apt/lists/*

# Pin the Mojo version so everyone gets the same results.
# When upgrading, change this line and the one in .github/workflows/ci.yml.
RUN pip install --no-cache-dir mojo==1.2.0

WORKDIR /workspace
CMD ["bash"]
