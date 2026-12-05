FROM python:3.12-slim-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        gcc-riscv64-linux-gnu libc6-dev-riscv64-cross qemu-user-static \
    && ln -s /usr/bin/qemu-riscv64-static /usr/local/bin/qemu-riscv64 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY Dockerfile VEX_SPEC.md check_tasks.py diagnose.py grade.py misreadings.py score.py task_inputs.py test_harness.py vex.py ./
COPY tasks/ ./tasks/
COPY vex4/ ./vex4/
