<script setup lang="ts">
import { ref } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { getErrorMessage } from '@/utils/errors'
import type { Listing } from '@/types/api'
import http from '@/api/http'

const props = defineProps<{
  listing: Listing
  disabled?: boolean
}>()

const emit = defineEmits<{
  statusChanged: [id: number, status: 'pending' | 'closed']
  deleted: [id: number]
}>()

const auth = useAuthStore()
const busy = defineModel<boolean>('busy', { default: false })
const error = ref('')

async function changeStatus(status: 'pending' | 'closed') {
  if (busy.value || props.disabled) return

  const id = props.listing.id
  busy.value = true
  error.value = ''

  try {
    await http.patch(`/listings/${id}/status`, { status })
    emit('statusChanged', id, status)
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    busy.value = false
  }
}

async function removeListing() {
  if (busy.value || props.disabled || !window.confirm('Удалить объявление и его фотографии? Это действие нельзя отменить.')) return

  const id = props.listing.id
  busy.value = true
  error.value = ''

  try {
    await http.delete(`/listings/${id}`)
    emit('deleted', id)
  } catch (e) {
    error.value = getErrorMessage(e)
  } finally {
    busy.value = false
  }
}
</script>

<template>
  <div v-if="auth.user?.id === listing.author_id" class="space-y-2">
    <div class="flex flex-col gap-2 sm:flex-row">
      <button
        v-if="listing.status === 'closed'"
        type="button"
        class="btn btn-success btn-outline"
        :disabled="busy || disabled"
        @click="changeStatus('pending')"
      >
        Разместить повторно
      </button>

      <button
        v-else
        type="button"
        class="btn btn-outline"
        :disabled="busy || disabled"
        @click="changeStatus('closed')"
      >
        Закрыть объявление
      </button>

      <button
        type="button"
        class="btn btn-error btn-outline"
        :disabled="busy || disabled"
        @click="removeListing"
      >
        Удалить объявление
      </button>
    </div>

    <p v-if="error" class="text-error text-sm" role="alert">{{ error }}</p>
  </div>
</template>
