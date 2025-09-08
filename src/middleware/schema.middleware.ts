// Valida formato de userId
export const validateUserId = (userId: string): boolean => {
  const regex = /^[a-zA-Z0-9_-]{3,50}$/;
  return regex.test(userId);
};

// Middleware principal para Lambda
export const userIdMiddleware = (userId?: string) => {
  if (!userId) return { valid: false, message: "userId es obligatorio" };
  if (!validateUserId(userId)) return { valid: false, message: "userId inválido" };
  return { valid: true };
};
