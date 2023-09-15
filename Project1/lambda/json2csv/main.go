package main

import (
	"bytes"
	"context"
	"lambda-golang/lib"
	"log"
	"os"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go/aws"
	"github.com/aws/aws-sdk-go/aws/session"
	"github.com/aws/aws-sdk-go/service/s3"
)

func Handler(ctx context.Context, s3Event events.S3Event) {
	log.Println("Request start...!!!")
	sess := session.Must(session.NewSession(&aws.Config{
		Region: aws.String(os.Getenv("AWS_REGION")),
	}))

	s3Client := s3.New(sess)

	for _, record := range s3Event.Records {
		s3Entity := record.S3

		// Get the JSON file from S3
		objInput := &s3.GetObjectInput{
			Bucket: &s3Entity.Bucket.Name,
			Key:    &s3Entity.Object.Key,
		}
		obj, err := s3Client.GetObject(objInput)
		if err != nil {
			log.Println("Could not get S3 object:", err)
			return
		}

		// load binary data from S3
		buf := new(bytes.Buffer)
		buf.ReadFrom(obj.Body)
		b := buf.Bytes()

		p := lib.Json2CSV{}
		process, err := p.Process(b)
		if err != nil {
			log.Println("Could not process JSON:", err)
			return
		}

		// Upload the CSV data to S3
		csvKey := s3Entity.Object.Key + ".csv"
		putInput := &s3.PutObjectInput{
			Bucket: &s3Entity.Bucket.Name,
			Key:    &csvKey,
			Body:   bytes.NewReader(process.GetCSV()),
		}
		_, err = s3Client.PutObject(putInput)
		if err != nil {
			log.Println("Could not upload CSV data:", err)
			return
		}
		log.Println("Successfully converted JSON to CSV and uploaded to S3")
	}
}

func main() {
	lambda.Start(Handler)
}
