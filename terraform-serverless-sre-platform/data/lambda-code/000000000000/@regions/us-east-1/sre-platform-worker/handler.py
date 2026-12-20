import json
import os
import logging

import boto3

logger = logging.getLogger()
logger.setLevel(logging.INFO)


endpoint = os.environ.get("FLOCI_ENDPOINT") or None


dynamodb = boto3.resource(
    "dynamodb",
    region_name = "us-east-1",
    endpoint_url = endpoint
)


table = dynamodb.Table(os.environ["TABLE_NAME"])

def lambda_handler(event, context):
    
    for record in event["Records"]:
        
        try:
            job = json.loads(record["body"])
            job_id = job["job_id"] 

            result = { 
                "job_id": job_id,
                "status": "COMPLETED",
                "message": "Background job processed successfully"
            }

            # Save result in S3
            s3.put_object(
                Bucket = os.environ["BUCKET_NAME"],
                Key = f"jobs/{job_id}.json",
                Body = json.dumps(result),
                ContentType = "application/json"
            )

            # Update DynamoDB
            table.update_item(
                key = {"job_id": job_id},
                UpdateExpression = "SET #s = :s",
                ExpressionAttributeNames = {
                    "#s": "status"
                },
                ExpressionAttributeValues = {
                    ":s": "COMPLETED" 
                }
            )

            # Publish notification
            sns.publish(
                TopicArn = os.environ["TOPIC_ARN"],
                Message = json.dumps(result),
                Subject = "Job Completed"
            ) 

            logger.info("Job completed: %s", job_id)

        except Exception:
            logger.exception("ERROR: Worker failed")
            raise

    return {
        "statusCode": 200,
        "body": "Job processed"
    }     


