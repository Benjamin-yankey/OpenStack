import json
import datetime

def lambda_handler(event, context):
    """
    Simple Lambda function that returns a greeting message
    """
    
    # Get the current time
    current_time = datetime.datetime.now().isoformat()
    
    # Extract name from query parameters if provided
    name = "World"
    if event.get('queryStringParameters') and event['queryStringParameters'].get('name'):
        name = event['queryStringParameters']['name']
    
    # Create response
    response_body = {
        'message': f'Hello, {name}!',
        'timestamp': current_time,
        'event_received': event.get('httpMethod', 'N/A'),
        'deployed_with': 'Terraform'
    }
    
    return {
        'statusCode': 200,
        'headers': {
            'Content-Type': 'application/json',
            'Access-Control-Allow-Origin': '*'
        },
        'body': json.dumps(response_body)
    }