import os
import uuid

import boto3
from botocore.client import Config

BUCKET = os.environ["S3_BUCKET"]
_cfg = Config(signature_version="s3v4", s3={"addressing_style": "path"})


def _client(endpoint):
    return boto3.client(
        "s3",
        endpoint_url=endpoint,
        aws_access_key_id=os.environ["S3_ACCESS_KEY"],
        aws_secret_access_key=os.environ["S3_SECRET_KEY"],
        region_name=os.environ.get("S3_REGION", "us-east-1"),
        config=_cfg,
    )


# Sadkovyi Yehor: у мережі Compose звертаюся до MinIO за іменем служби.
s3 = _client(os.environ["S3_ENDPOINT"])
# Sadkovyi Yehor: для браузера підписую URL з адресою localhost.
s3_public = _client(os.environ.get("S3_PUBLIC_ENDPOINT", os.environ["S3_ENDPOINT"]))


def upload(fileobj, filename, content_type):
    key = f"uploads/{uuid.uuid4().hex}-{filename}"
    s3.upload_fileobj(fileobj, BUCKET, key, ExtraArgs={"ContentType": content_type})
    return key


def list_keys(prefix="uploads/"):
    response = s3.list_objects_v2(Bucket=BUCKET, Prefix=prefix)
    return [obj["Key"] for obj in response.get("Contents", [])]


def presigned(key, seconds=900):
    return s3_public.generate_presigned_url(
        "get_object",
        Params={"Bucket": BUCKET, "Key": key},
        ExpiresIn=seconds,
    )
