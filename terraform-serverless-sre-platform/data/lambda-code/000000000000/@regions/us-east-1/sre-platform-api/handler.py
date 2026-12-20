import json
import os
import uuid
import logging
from datetime import datetime, timezone


import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)


endpoint = os.environ.get("FLOCI_ENDPOINT") or None

dynamodb = boto3.resource(
    "dynamodb",
    region_name = "us-east-1",
    endpoint_url = endpoint
)


sqs = boto3.client(
    "sqs",
    region_name = "us-east-1",
    endpoint_url = endpoint
)


table = dynamodb.Table(os.environ["TABLE_NAME"] )

def lambda_handler(event, context):

    try:
        body = json.loads(event.get("body") or "{}")

        job_id = str(uuid.uuid4())

        job = { 
            "job_id": job_id,
            "job_name": body.get("job_name", "demo-id"),
            "status": "QUEUED",
            "created_at": datetime.now(timezone.utc).isoformat()
        }

        # Save job in DynamoDB
        table.put_item(Item=job)

        # Send job to SQS
        sqs.send_message(
            QueueUrl=os.environ["QUEUE_URL"],
            MessageBody=json.dumps(job)
        )

        logger.info("Job submitted: %s", job_id)

        return {
            "statusCode": 202,
            "headers": {
                "Content-Type": "application/json"
            }, 
            "body": json.dump({
                "message": "Job submitted successfully",
                "job_id": job_id,
                "status": "QUEUED"
            })
        }     
   
    except Exception:
        logger.exception("ERROR: Job submission failed")
        raise
