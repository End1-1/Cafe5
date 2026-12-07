<script setup>
import ResponsiveImage from './ResponsiveImage.vue'
import { formatPrice } from '../api'

defineProps({
  dish: { type: Object, default: null },
})
defineEmits(['close'])
</script>

<template>
  <div
    v-if="dish"
    class="fixed inset-0 z-50 flex items-end sm:items-center justify-center bg-black/75 p-3"
    @click.self="$emit('close')"
  >
    <div class="w-full max-w-sm card-frame aspect-[3/4] bg-black">
      <ResponsiveImage :image="dish.f_image" :alt="dish.f_name" />
      <div class="card-overlay !pb-4">
        <div class="name-gold text-base leading-snug px-3">{{ dish.f_name }}</div>
        <div v-if="dish.f_description" class="text-white/70 text-xs mt-2 px-3">{{ dish.f_description }}</div>
        <div class="price text-lg mt-2">{{ formatPrice(dish.f_price) }}</div>
        <button type="button" class="mt-3 text-xs uppercase tracking-wide text-white/70" @click="$emit('close')">
          Close
        </button>
      </div>
    </div>
  </div>
</template>
