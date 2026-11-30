FROM postgres:16-bookworm@sha256:bb3e1a57e5407e0a5280b4211980a5e537f4abd234a87014ac979849a78dd825
RUN apt-get update && apt-get install --no-install-recommends -y python3 ca-certificates && rm -rf /var/lib/apt/lists/*
COPY run_sql.py /usr/local/bin/run_sql.py
USER postgres
ENTRYPOINT ["python3", "/usr/local/bin/run_sql.py"]
