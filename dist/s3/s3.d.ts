interface IS3Payload {
    data: string;
    contentType: string;
    bucket: string;
    userId: string;
}
export declare class S3Service {
    private readonly s3Client;
    constructor();
    upload(payload: IS3Payload): Promise<{
        key: string;
        url: string;
    }>;
    private getUrl;
}
export {};
//# sourceMappingURL=s3.d.ts.map