import { GetObjectCommand, PutObjectCommand, S3Client, } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";
export class S3Service {
    s3Client = new S3Client({});
    constructor() { }
    async upload(payload) {
        try {
            // Buffer
            const body = Buffer.from(payload.data.replace(/^data:image\/\w+;base64,/, ""), "base64");
            console.log("body", body);
            const params = new PutObjectCommand({
                Bucket: payload.bucket,
                Key: payload.userId,
                Body: body,
                ContentEncoding: "base64",
                ContentType: payload.contentType,
            });
            console.log("params", params);
            const res = await this.s3Client.send(params);
            // url firmada
            console.log("res s3", res);
            return {
                key: payload.userId,
                url: await this.getUrl(payload.bucket, payload.userId),
            };
        }
        catch (error) {
            console.error(error);
            throw error;
        }
    }
    async getUrl(bucket, key) {
        try {
            const command = new GetObjectCommand({
                Bucket: bucket,
                Key: key,
            });
            const url = await getSignedUrl(this.s3Client, command, {
                expiresIn: 3600,
            });
            return url;
        }
        catch (error) {
            console.error("error at signing url", error);
            throw error;
        }
    }
}
//# sourceMappingURL=s3.js.map