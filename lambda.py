import json
import urllib.parse

def lambda_handler(event, context):

    for record in event["Records"]:

        body = json.loads(record["body"])

        for s3_record in body["Records"]:

            bucket = s3_record["s3"]["bucket"]["name"]

            key = urllib.parse.unquote_plus(
                s3_record["s3"]["object"]["key"]
            )

            print(f"Bucket: {bucket}")
            print(f"Uploaded File: {key}")

    return {
        "statusCode": 200
    }