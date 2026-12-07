<script setup>
import { computed } from 'vue'
import { formatItemPrice } from '../api'

const props = defineProps({
  block: { type: Object, required: true },
  framed: { type: Boolean, default: true },
})
defineEmits(['open'])

function isHeader(item) {
  return item.f_kind === 'header'
}
function isText(item) {
  return item.f_kind === 'text'
}
function isPrice(item) {
  return item.f_kind === 'price'
}
function canOpen(item) {
  return item.f_kind === 'dish' && Number(item.f_qrmenu_id) > 0
}

const showBullets = computed(() => {
  const v = props.block?.f_show_bullets
  if (v === undefined || v === null || v === '') return true
  return Number(v) !== 0
})

/** Pricelist always uses package-like frame + solid row rules. */
const isPricelist = computed(() => String(props.block?.f_type || '').toLowerCase() === 'pricelist')
const useFrame = computed(() => props.framed || isPricelist.value)
</script>

<template>
  <div
    class="pricelist"
    :class="{
      'pricelist--framed': useFrame,
      'pricelist--cols2': Number(block.f_columns) === 2,
      'pricelist--no-bullets': !showBullets,
    }"
  >
    <div v-if="block.f_image?.jpeg || block.f_image?.webp" class="pricelist__decor">
      <img :src="block.f_image.webp || block.f_image.jpeg" alt="" />
    </div>
    <div class="pricelist__body">
      <template v-for="item in block.items || []" :key="item.f_id + '-' + item.f_queue">
        <div v-if="isHeader(item)" class="pricelist__header">{{ item.f_name }}</div>
        <div v-else-if="isText(item)" class="pricelist__text">{{ item.f_name }}</div>
        <div v-else-if="isPrice(item)" class="pricelist__price-only price">
          {{ formatItemPrice(item) }}
        </div>
        <button
          v-else
          type="button"
          class="pricelist__row"
          :class="{ stoplist: Number(item.f_stoplist) >= 0 }"
          :disabled="!canOpen(item)"
          @click="canOpen(item) && $emit('open', item)"
        >
          <span v-if="showBullets" class="pricelist__bullet" aria-hidden="true" />
          <span class="pricelist__name">{{ item.f_name }}</span>
          <span class="price pricelist__price">{{ formatItemPrice(item) }}</span>
        </button>
      </template>
    </div>
  </div>
</template>

<style scoped>
.pricelist {
  position: relative;
  color: #fff;
}
.pricelist--framed {
  border: 2px solid #fff;
  border-radius: 18px;
  padding: 0;
  overflow: hidden;
}
.pricelist--cols2 .pricelist__body {
  column-count: 2;
  column-gap: 0;
}
.pricelist__decor {
  position: absolute;
  right: 10px;
  top: 10px;
  width: 56px;
  height: 56px;
  border-radius: 50%;
  overflow: hidden;
  opacity: 0.9;
  pointer-events: none;
  z-index: 1;
}
.pricelist__decor img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}
.pricelist__header {
  font-size: 15px;
  font-weight: 700;
  letter-spacing: 0.04em;
  color: #fff;
  text-transform: uppercase;
  margin: 0;
  padding: 12px 16px;
  break-inside: avoid;
}
.pricelist__text {
  font-size: 13px;
  color: rgba(255, 255, 255, 0.75);
  margin: 0;
  padding: 10px 16px;
}
.pricelist__price-only {
  margin: 0;
  padding: 10px 16px;
  text-align: center;
  font-size: 16px;
  font-weight: 700;
}
.pricelist__row {
  width: 100%;
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 12px 16px;
  text-align: left;
  background: transparent;
  border: 0;
  color: inherit;
  cursor: pointer;
  break-inside: avoid;
}
.pricelist__row:disabled {
  cursor: default;
}
/* Solid white rules between rows — full width to the frame */
.pricelist--framed .pricelist__body > * + * {
  border-top: 2px solid #fff;
}
.pricelist:not(.pricelist--framed) .pricelist__body > * + * {
  border-top: 1px solid rgba(255, 255, 255, 0.2);
}
.pricelist:not(.pricelist--framed) .pricelist__row,
.pricelist:not(.pricelist--framed) .pricelist__header,
.pricelist:not(.pricelist--framed) .pricelist__text {
  padding-left: 0;
  padding-right: 0;
}
.pricelist__bullet {
  display: block;
  flex: 0 0 7px;
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: #fff;
  align-self: center;
}
.pricelist__name {
  flex: 1 1 auto;
  min-width: 0;
  font-size: 14px;
  line-height: 1.35;
  background-image: none;
  border-bottom: 0;
}
.pricelist__price {
  flex: 0 0 auto;
  margin-left: auto;
  font-size: 14px;
  white-space: nowrap;
}
</style>
