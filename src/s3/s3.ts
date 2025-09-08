import { S3Client, GetObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

const s3 = new S3Client({}); // Cliente S3
const BUCKET_NAME = process.env.AVATAR_BUCKET || "user-avatars"; // Bucket de avatares

export const getObjectSignedUrl = async (key: string) => {
  const command = new GetObjectCommand({
    Bucket: BUCKET_NAME,
    Key: key,
  });

  return await getSignedUrl(s3, command, { expiresIn: 3600 }); // URL válida 1 hora
};
