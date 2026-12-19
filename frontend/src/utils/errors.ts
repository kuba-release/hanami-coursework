import { isAxiosError } from 'axios'

export function getErrorMessage(error: unknown): string {
  if (isAxiosError<{ message?: string | string[] }>(error)) {
    if (error.code === 'ECONNABORTED' || error.code === 'ETIMEDOUT') {
      return 'Сервер долго не отвечает. Обновите страницу, чтобы проверить результат.'
    }
    const message = error.response?.data?.message
    if (typeof message === 'string' && message) return message
    if (Array.isArray(message) && message.length) return message.join(', ')
  }

  if (error instanceof Error && error.message) return error.message
  if (typeof error === 'string' && error) return error
  return 'Не удалось выполнить запрос.'
}
