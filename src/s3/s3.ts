import { S3Client, GetObjectCommand } from "@aws-sdk/client-s3";
import { getSignedUrl } from "@aws-sdk/s3-request-presigner";

const s3 = new S3Client({});
const BUCKET_NAME = process.env.AVATAR_BUCKET || "files-bucket-storage-23";

export const getObjectSignedUrl = async (key: string) => {
  if (!key) return null;

  // Si ya es una URL completa, la devolvemos tal cual
  if (key.startsWith("http")) {
    return key;
  }

  // Si es solo el nombre del archivo, generamos una URL firmada
  const command = new GetObjectCommand({
    Bucket: BUCKET_NAME,
    Key: key,
  });

  return await getSignedUrl(s3, command, { expiresIn: 3600 });
};
