<script setup>
import { useLazyMount } from '../composables/useLazyMount'

defineProps({
  image: { type: Object, default: () => ({}) },
  alt: { type: String, default: '' },
  round: { type: Boolean, default: false },
})

const { el, visible } = useLazyMount('240px 0px')
</script>

<template>
  <div ref="el" class="w-full h-full" :class="round ? 'rounded-full overflow-hidden' : ''">
    <picture v-if="visible && (image?.avif || image?.webp || image?.jpeg)" class="block w-full h-full">
      <source v-if="image.avif" type="image/avif" :srcset="image.avif" />
      <source v-if="image.webp" type="image/webp" :srcset="image.webp" />
      <img
        :src="image.jpeg || image.webp || image.avif"
        :alt="alt"
        loading="lazy"
        decoding="async"
        class="w-full h-full object-cover"
      />
    </picture>
    <div v-else class="w-full h-full bg-[#1a1a1a]" />
  </div>
</template>
