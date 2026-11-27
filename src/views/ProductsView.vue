<template>
  <v-container fluid class="pa-3 pa-md-5">
    <div class="d-flex flex-wrap justify-space-between align-center mb-4">
      <div class="mb-2 mb-md-0">
        <h1 class="headline font-weight-bold">Produk</h1>
        <div class="caption grey--text text--darken-1">Produk retail dan produksi sendiri, lengkap dengan resep dan gambar cover display.</div>
      </div>
      <div class="d-flex align-center">
        <v-btn outlined rounded class="mr-2" :color="$vuetify.theme.dark ? 'white' : ''" @click="openCategoryDialog">Kategori</v-btn>
        <v-btn color="#0f4c3a" dark rounded depressed @click="openAddDialog">
          <v-icon left small>mdi-plus</v-icon> Produk Baru
        </v-btn>
      </div>
    </div>

    <v-alert v-if="errorMessage && !dialogCat && !dialogAdd && !dialogOpname" type="error" dense outlined class="rounded-lg mb-4">
      {{ errorMessage }}
    </v-alert>

    <!-- Kotak Pencarian Produk -->
    <v-card flat outlined class="rounded-xl pa-3 mb-4" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <v-text-field
        v-model="searchQuery"
        label="Cari nama produk atau SKU..."
        prepend-inner-icon="mdi-magnify"
        outlined
        dense
        clearable
        hide-details
        class="rounded-lg"
      ></v-text-field>
    </v-card>

    <!-- Tabel Daftar Produk -->
    <v-card flat outlined class="rounded-xl overflow-hidden" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div v-if="isLoading" class="text-center py-8">
        <v-progress-circular indeterminate color="#0f4c3a"></v-progress-circular>
        <div class="caption grey--text mt-2">Memuat daftar produk...</div>
      </div>

      <div v-else style="overflow-x: auto;">
        <v-simple-table style="min-width: 750px;">
          <thead>
            <tr>
              <th style="width: 70px;">Cover</th>
              <th>Produk</th>
              <th>Kategori</th>
              <th>Tipe</th>
              <th>Harga</th>
              <th>Stok</th>
              <th class="text-right">Aksi</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="displayedProducts.length === 0">
              <td colspan="7" class="text-center py-8 grey--text">Belum ada data produk yang ditemukan.</td>
            </tr>
            <tr v-for="p in displayedProducts" :key="p.id">
              <td>
                <v-avatar size="44" class="grey lighten-3 rounded-lg" tile>
                  <img v-if="p.cover" :src="p.cover" alt="Cover" style="object-fit: cover;" />
                  <v-icon v-else small color="grey">mdi-image-outline</v-icon>
                </v-avatar>
              </td>
              <td>
                <div class="font-weight-bold">{{ p.title }}</div>
                <div class="caption grey--text">{{ p.sku || '-' }} · {{ p.unit || 'pcs' }}</div>
              </td>
              <td class="font-weight-medium">
                {{ getCategoryName(p) }}
              </td>
              <td>
                <v-chip
                  v-if="p.source_type === 'raw_material'"
                  x-small
                  :color="$vuetify.theme.dark ? 'teal darken-4' : 'teal lighten-5'"
                  :class="$vuetify.theme.dark ? 'teal--text text--lighten-3' : 'teal--text'"
                  class="font-weight-bold"
                >
                  Bahan Dijual
                </v-chip>
                <v-chip
                  v-else
                  x-small
                  :color="$vuetify.theme.dark ? (p.product_type === 'resep' ? 'purple darken-4' : 'blue darken-4') : (p.product_type === 'resep' ? 'purple lighten-5' : 'blue lighten-5')"
                  :class="$vuetify.theme.dark ? (p.product_type === 'resep' ? 'purple--text text--lighten-3' : 'blue--text text--lighten-3') : (p.product_type === 'resep' ? 'purple--text' : 'blue--text')"
                  class="font-weight-bold"
                >
                  {{ p.product_type === 'resep' ? 'Resep' : 'Retail' }}
                </v-chip>
              </td>
              <td class="font-weight-bold tabular-num">Rp {{ Number(p.price || 0).toLocaleString('id-ID') }}</td>
              <td class="tabular-num">{{ p.stock !== null && p.stock !== undefined ? p.stock : '—' }}</td>
              <td class="text-right">
                <template v-if="p.source_type === 'raw_material'">
                  <v-btn text x-small color="#0f4c3a" class="mr-1" @click="openOpname(p)">Opname</v-btn>
                  <v-btn text x-small color="blue" :to="{ name: 'RawMaterials' }">Atur di Bahan Baku</v-btn>
                </template>
                <template v-else>
                  <v-btn v-if="p.product_type !== 'resep'" text x-small color="#0f4c3a" class="mr-1" @click="openOpname(p)">Opname</v-btn>

                  <v-btn icon x-small color="blue" class="mr-1" @click="openEditDialog(p)">
                    <v-icon small>mdi-pencil-outline</v-icon>
                  </v-btn>

                  <v-btn
                    icon
                    x-small
                    color="red"
                    :loading="deletingId === p.id"
                    @click="deleteProduct(p.id)"
                  >
                    <v-icon small>mdi-delete-outline</v-icon>
                  </v-btn>
                </template>
              </td>
            </tr>
          </tbody>
        </v-simple-table>
      </div>

      <!-- Footer Paging (10, 20, 50 data) -->
      <div class="d-flex flex-wrap justify-space-between align-center pa-3 border-top">
        <div class="d-flex flex-wrap align-center mb-2 mb-sm-0">
          <span class="caption grey--text mr-2">Tampilkan:</span>
          <v-select
            v-model="perPage"
            :items="[10, 20, 50]"
            outlined
            dense
            hide-details
            class="rounded-lg"
            style="width: 85px;"
            @change="onPerPageChange"
          ></v-select>
          <span class="caption grey--text ml-3 tabular-num">
            Menampilkan {{ rangeText }} dari {{ effectiveTotal }} data
          </span>
        </div>

        <v-pagination
          v-model="page"
          :length="effectiveLastPage"
          :total-visible="5"
          color="#0f4c3a"
          circle
          @input="onPageChange"
        ></v-pagination>
      </div>
    </v-card>

    <!-- Dialog Kelola Kategori -->
    <v-dialog v-model="dialogCat" max-width="400" persistent>
      <v-card class="rounded-xl pa-5" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
        <div class="d-flex justify-space-between align-center mb-3">
          <h3 class="headline font-weight-bold">Kategori Produk</h3>
          <v-btn icon small :disabled="isSavingCat || Boolean(deletingCategoryId)" @click="dialogCat = false">
            <v-icon>mdi-close</v-icon>
          </v-btn>
        </div>

        <v-alert v-if="warningMessage" type="warning" dense outlined class="rounded-lg mb-3">
          {{ warningMessage }}
        </v-alert>

        <v-alert v-if="errorMessage" type="error" dense outlined class="rounded-lg mb-3">
          {{ errorMessage }}
        </v-alert>

        <div class="mb-3">
          <div v-if="categoriesList.length === 0" class="caption grey--text py-1">
            Belum ada kategori.
          </div>
          <v-chip
            v-for="cat in categoriesList"
            :key="cat.id"
            small
            close
            :disabled="Boolean(deletingCategoryId)"
            class="mr-1 mb-2"
            :color="$vuetify.theme.dark ? '#2d2d2d' : 'grey lighten-3'"
            @click:close="deleteCategory(cat)"
          >
            {{ cat.name }}
          </v-chip>
        </div>

        <v-text-field
          v-model="newCategoryName"
          label="Nama Kategori Baru"
          placeholder="Misal: Kopi Botolan"
          outlined
          dense
          class="rounded-lg mb-2"
        ></v-text-field>

        <v-btn
          block
          color="#0f4c3a"
          dark
          rounded
          depressed
          :loading="isSavingCat"
          :disabled="!newCategoryName.trim()"
          @click="saveCategory"
        >
          Tambah Kategori
        </v-btn>
      </v-card>
    </v-dialog>

    <!-- Dialog Form Tambah / Edit Produk -->
    <v-dialog v-model="dialogAdd" max-width="560" persistent>
      <v-card class="rounded-xl pa-5" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
        <div class="d-flex justify-space-between align-center mb-3">
          <h3 class="headline font-weight-bold">{{ isEditMode ? 'Edit Produk' : 'Tambah Produk Baru' }}</h3>
          <v-btn icon small :disabled="isSaving" @click="dialogAdd = false"><v-icon>mdi-close</v-icon></v-btn>
        </div>

        <v-alert v-if="errorMessage" type="error" dense outlined class="rounded-lg mb-3">
          {{ errorMessage }}
        </v-alert>

        <v-text-field v-model="form.sku" label="SKU (kosongkan untuk auto-generate)" outlined dense class="rounded-lg mb-1"></v-text-field>
        <v-text-field v-model="form.title" label="Nama Produk" outlined dense class="rounded-lg mb-1"></v-text-field>

        <v-select
          v-model="form.category_id"
          :items="categoriesList"
          item-text="name"
          item-value="id"
          label="Kategori"
          outlined
          dense
          class="rounded-lg mb-1"
        ></v-select>

        <!-- Input Cover / Gambar Produk -->
        <div class="caption font-weight-bold mb-1">Gambar Cover Display</div>
        <div class="d-flex align-center mb-3">
          <v-avatar size="56" class="mr-3 grey lighten-3 rounded-lg" tile>
            <img v-if="previewCoverUrl" :src="previewCoverUrl" alt="Preview" style="object-fit: cover;" />
            <v-icon v-else color="grey">mdi-image-outline</v-icon>
          </v-avatar>
          <div class="flex-grow-1">
            <v-file-input
              v-model="coverFile"
              label="Pilih file gambar (PNG/JPG)"
              accept="image/png, image/jpeg, image/jpg"
              outlined
              dense
              hide-details
              class="rounded-lg"
              prepend-icon="mdi-camera"
              @change="previewCoverImage"
            ></v-file-input>
            <v-btn
              v-if="isEditMode && previewCoverUrl"
              x-small
              text
              color="red"
              class="mt-1 px-0"
              @click="clearCoverImage"
            >
              <v-icon left x-small>mdi-close-circle-outline</v-icon> Hapus Gambar
            </v-btn>
          </div>
        </div>

        <v-select
          v-model="form.unit"
          :items="unitOptions"
          label="Satuan Produk"
          outlined
          dense
          class="rounded-lg mb-1"
        ></v-select>

        <v-select
          v-model="form.product_type"
          :items="productTypes"
          item-text="text"
          item-value="value"
          label="Tipe Produk"
          outlined
          dense
          class="rounded-lg mb-1"
        ></v-select>

        <v-text-field
          v-model.number="form.cost_price"
          label="Harga Modal / HPP (Rp)"
          type="number"
          min="0"
          outlined
          dense
          class="rounded-lg mb-1"
        ></v-text-field>

        <v-text-field
          v-model.number="form.price"
          label="Harga Jual Offline (Rp)"
          type="number"
          min="0"
          outlined
          dense
          class="rounded-lg mb-1"
        ></v-text-field>

        <!-- Ringkasan Margin & Rekomendasi Harga Jual untuk Produk Resep -->
        <v-alert
          v-if="form.product_type === 'resep' && estimatedRecipeHpp > 0"
          dense
          text
          :type="priceWarningType"
          class="rounded-lg mb-2 py-2"
        >
          <div class="d-flex flex-wrap justify-space-between align-center">
            <span class="caption font-weight-bold tabular-num">
              Estimasi HPP Resep: Rp {{ formatRupiah(estimatedRecipeHpp) }}
            </span>
            <span class="caption tabular-num">
              Acuan Jual (2x–3x): Rp {{ formatRupiah(estimatedRecipeHpp * 2) }} – Rp {{ formatRupiah(estimatedRecipeHpp * 3) }}
            </span>
          </div>
          <div v-if="Number(form.price) > 0" class="caption mt-1 tabular-num">
            Margin saat ini:
            <strong>Rp {{ formatRupiah(Number(form.price) - effectiveHppReference) }}</strong>
            ({{ marginPercentage.toFixed(1) }}% dari harga jual)
          </div>
        </v-alert>

        <v-text-field
          v-if="form.product_type === 'retail'"
          v-model.number="form.stock"
          label="Stok Awal"
          type="number"
          min="0"
          outlined
          dense
          class="rounded-lg mb-3"
        ></v-text-field>

        <!-- Komponen Resep Bahan Baku + Estimasi HPP -->
        <div v-if="form.product_type === 'resep'" class="mb-4 pa-3 rounded-xl" :style="{ backgroundColor: $vuetify.theme.dark ? '#2d2d2d' : '#f5f5f5' }">
          <div class="d-flex justify-space-between align-center mb-2">
            <div>
              <div class="subtitle-2 font-weight-bold">Komponen Bahan Baku Resep</div>
              <div class="caption grey--text">Diurutkan terbaru di atas (descending pendaftaran)</div>
            </div>
            <v-btn x-small color="#0f4c3a" dark depressed @click="addRecipeRow">
              <v-icon left x-small>mdi-plus</v-icon> Tambah Bahan
            </v-btn>
          </div>

          <v-alert
            v-if="hasDuplicateRecipeMaterial"
            type="error"
            dense
            outlined
            class="rounded-lg mb-2 py-1"
          >
            Bahan baku sudah didaftarkan pada resep ini: <strong>{{ duplicateRecipeNames.join(', ') }}</strong>. Setiap bahan baku hanya boleh didaftarkan satu kali.
          </v-alert>

          <div v-if="form.recipes.length === 0" class="caption grey--text text-center py-2">
            Belum ada bahan baku ditambahkan. Klik tombol di atas.
          </div>

          <div
            v-for="(recipe, index) in sortedRecipeRows"
            :key="recipe._key || index"
            class="mb-2 pa-2 rounded-lg"
            :style="{
              border: isRecipeRowDuplicate(recipe) ? '1px solid #e53935' : '1px solid transparent'
            }"
          >
            <div class="d-flex align-center">
              <v-select
                v-model="recipe.raw_material_id"
                :items="getSelectableRawMaterials(recipe)"
                item-text="name"
                item-value="id"
                label="Pilih Bahan Baku"
                outlined
                dense
                hide-details
                class="rounded-lg mr-2"
                @change="(val) => onRecipeMaterialChange(recipe, val)"
              ></v-select>

              <v-text-field
                v-model.number="recipe.qty_needed"
                label="Takaran"
                type="number"
                step="0.0001"
                min="0"
                outlined
                dense
                hide-details
                class="rounded-lg mr-2"
                style="max-width: 110px;"
              ></v-text-field>

              <v-btn icon x-small color="red" @click="removeRecipeRow(recipe)">
                <v-icon small>mdi-delete-outline</v-icon>
              </v-btn>
            </div>
            <div class="caption grey--text mt-1 d-flex justify-space-between tabular-num">
              <span>{{ getMaterialCostHint(recipe) }}</span>
              <span class="font-weight-medium">
                Subtotal: Rp {{ formatRupiah(getRecipeLineCost(recipe)) }}
              </span>
            </div>
            <div v-if="isRecipeRowDuplicate(recipe)" class="caption red--text font-weight-medium mt-1">
              Bahan baku ini sudah terdaftar di baris lain.
            </div>
          </div>

          <v-divider class="my-2"></v-divider>

          <div class="d-flex justify-space-between align-center">
            <div>
              <div class="caption grey--text">Total Estimasi HPP Resep</div>
              <div class="subtitle-1 font-weight-bold teal--text text--darken-3 tabular-num">
                Rp {{ formatRupiah(estimatedRecipeHpp) }}
              </div>
            </div>
            <v-btn
              x-small
              outlined
              color="#0f4c3a"
              :disabled="estimatedRecipeHpp <= 0"
              @click="applyEstimatedHppToCostPrice"
            >
              <v-icon left x-small>mdi-calculator</v-icon> Pakai ke Harga Modal
            </v-btn>
          </div>
        </div>

        <v-btn
          block
          color="#0f4c3a"
          dark
          rounded
          depressed
          :loading="isSaving"
          :disabled="!isProductFormValid"
          @click="submitProductForm"
        >
          {{ isEditMode ? 'Simpan Perubahan' : 'Simpan Produk' }}
        </v-btn>
      </v-card>
    </v-dialog>

    <!-- Dialog Opname -->
    <v-dialog v-model="dialogOpname" max-width="360" persistent>
      <v-card class="rounded-xl pa-5" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
        <div class="d-flex justify-space-between align-center mb-3">
          <h3 class="subtitle-1 font-weight-bold">Stok Opname: {{ opnameTarget && opnameTarget.title }}</h3>
          <v-btn icon small :disabled="isSavingOpname" @click="dialogOpname = false"><v-icon>mdi-close</v-icon></v-btn>
        </div>

        <v-alert v-if="errorMessage" type="error" dense outlined class="rounded-lg mb-3">
          {{ errorMessage }}
        </v-alert>

        <v-text-field
          v-model.number="actualStock"
          label="Stok Fisik Aktual"
          type="number"
          min="0"
          outlined
          dense
          class="rounded-lg mb-3"
        ></v-text-field>
        <v-btn
          block
          color="#0f4c3a"
          dark
          rounded
          depressed
          :loading="isSavingOpname"
          @click="saveOpname"
        >
          Update Stok
        </v-btn>
      </v-card>
    </v-dialog>
  </v-container>
</template>

<script>
import { mapGetters } from 'vuex';
import apiClient from '@/services/api';

export default {
  name: 'ProductsView',
  data: () => ({
    searchQuery: '',
    searchTimer: null,
    page: 1,
    perPage: 10,
    apiRecords: [],
    apiPagination: null,
    dialogAdd: false,
    dialogCat: false,
    dialogOpname: false,
    opnameTarget: null,
    actualStock: 0,
    newCategoryName: '',
    isLoading: false,
    isSaving: false,
    isSavingCat: false,
    isSavingOpname: false,
    deletingId: null,
    deletingCategoryId: null,
    errorMessage: '',
    warningMessage: '',
    categoriesList: [],
    rawMaterialsList: [],
    coverFile: null,
    previewCoverUrl: '',
    removeCover: false,
    unitOptions: ['pcs', 'cup', 'botol', 'porsi', 'box', 'pack', 'bowl', 'plate'],
    productTypes: [
      { text: 'Retail', value: 'retail' },
      { text: 'Resep', value: 'resep' }
    ],
    isEditMode: false,
    editProductId: null,
    recipeSeq: 1,
    form: {
      sku: '',
      title: '',
      category_id: null,
      unit: 'pcs',
      product_type: 'retail',
      cost_price: 0,
      price: 0,
      stock: 10,
      recipes: [],
    },
  }),
  computed: {
    ...mapGetters(['products']),
    hasApiPaginatedPayload() {
      return Array.isArray(this.apiRecords) && this.apiPagination !== null;
    },
    fallbackFilteredList() {
      const list = Array.isArray(this.products) ? this.products : [];
      if (!this.searchQuery) return list;
      const q = this.searchQuery.toLowerCase();
      return list.filter((p) =>
        (p.title && p.title.toLowerCase().includes(q)) ||
        (p.sku && p.sku.toLowerCase().includes(q))
      );
    },
    effectiveTotal() {
      if (this.hasApiPaginatedPayload && this.apiPagination.total !== undefined) {
        return Number(this.apiPagination.total || 0);
      }
      return this.fallbackFilteredList.length;
    },
    effectiveLastPage() {
      if (this.hasApiPaginatedPayload && this.apiPagination.last_page !== undefined) {
        return Math.max(1, Number(this.apiPagination.last_page || 1));
      }
      return Math.max(1, Math.ceil(this.fallbackFilteredList.length / this.perPage));
    },
    displayedProducts() {
      if (this.hasApiPaginatedPayload) {
        return this.apiRecords;
      }
      const start = (this.page - 1) * this.perPage;
      return this.fallbackFilteredList.slice(start, start + this.perPage);
    },
    rangeText() {
      if (this.effectiveTotal === 0 || this.displayedProducts.length === 0) {
        return '0–0';
      }
      if (this.hasApiPaginatedPayload && this.apiPagination.from !== undefined && this.apiPagination.to !== undefined) {
        return `${this.apiPagination.from}–${this.apiPagination.to}`;
      }
      const start = (this.page - 1) * this.perPage + 1;
      const end = Math.min(this.effectiveTotal, start + this.displayedProducts.length - 1);
      return `${start}–${end}`;
    },
    sortedRecipeRows() {
      if (!Array.isArray(this.form.recipes)) return [];
      return [...this.form.recipes].sort((a, b) => {
        const orderA = Number(a && a._order !== undefined ? a._order : 0);
        const orderB = Number(b && b._order !== undefined ? b._order : 0);
        return orderB - orderA;
      });
    },
    duplicateRecipeMaterialIds() {
      const counts = new Map();
      (this.form.recipes || []).forEach((r) => {
        const normId = this.normalizeId(r && r.raw_material_id);
        if (normId !== null) {
          counts.set(normId, (counts.get(normId) || 0) + 1);
        }
      });
      const dupIds = new Set();
      counts.forEach((cnt, id) => {
        if (cnt > 1) dupIds.add(id);
      });
      return dupIds;
    },
    hasDuplicateRecipeMaterial() {
      return this.duplicateRecipeMaterialIds.size > 0;
    },
    duplicateRecipeNames() {
      const names = [];
      this.duplicateRecipeMaterialIds.forEach((id) => {
        const rm = this.findRawMaterial(id);
        names.push(rm && rm.name ? rm.name : `ID #${id}`);
      });
      return names;
    },
    estimatedRecipeHpp() {
      if (this.form.product_type !== 'resep' || !Array.isArray(this.form.recipes)) {
        return 0;
      }
      const total = this.form.recipes.reduce((sum, r) => sum + this.getRecipeLineCost(r), 0);
      return Math.round(total * 100) / 100;
    },
    effectiveHppReference() {
      const manualCost = Number(this.form.cost_price || 0);
      if (this.form.product_type === 'resep') {
        return manualCost > 0 ? manualCost : this.estimatedRecipeHpp;
      }
      return manualCost;
    },
    marginPercentage() {
      const sell = Number(this.form.price || 0);
      if (sell <= 0) return 0;
      return ((sell - this.effectiveHppReference) / sell) * 100;
    },
    priceWarningType() {
      const sell = Number(this.form.price || 0);
      if (sell <= 0 || this.estimatedRecipeHpp <= 0) return 'info';
      if (sell <= this.estimatedRecipeHpp) return 'error';
      if (sell < this.estimatedRecipeHpp * 1.5) return 'warning';
      return 'success';
    },
    isProductFormValid() {
      const titleOk = Boolean(this.form.title && this.form.title.trim());
      const catOk = Boolean(this.form.category_id);
      const priceOk = !Number.isNaN(Number(this.form.price)) && Number(this.form.price) > 0;
      if (!titleOk || !catOk || !priceOk) return false;

      if (this.form.product_type === 'resep') {
        if (this.hasDuplicateRecipeMaterial) return false;
        if (this.form.recipes.length > 0) {
          return this.form.recipes.every(
            (r) => Boolean(r.raw_material_id) && !Number.isNaN(Number(r.qty_needed)) && Number(r.qty_needed) > 0
          );
        }
      }
      return true;
    },
  },
  watch: {
    searchQuery() {
      this.page = 1;
      if (this.hasApiPaginatedPayload) {
        clearTimeout(this.searchTimer);
        this.searchTimer = setTimeout(() => {
          this.loadProducts();
        }, 250);
      }
    },
  },
  async created() {
    await Promise.all([
      this.loadCategories(),
      this.loadRawMaterials(),
      this.loadProducts(),
    ]);
  },
  beforeDestroy() {
    if (this.searchTimer) {
      clearTimeout(this.searchTimer);
    }
  },
  methods: {
    formatRupiah(val) {
      return Number(val || 0).toLocaleString('id-ID', { maximumFractionDigits: 2 });
    },
    findRawMaterial(rawMaterialId) {
      const targetId = this.normalizeId(rawMaterialId);
      if (targetId === null) return null;
      return this.rawMaterialsList.find((rm) => this.normalizeId(rm.id) === targetId) || null;
    },
    isRecipeRowDuplicate(recipe) {
      const normId = this.normalizeId(recipe && recipe.raw_material_id);
      if (normId === null) return false;
      return this.duplicateRecipeMaterialIds.has(normId);
    },
    getSelectableRawMaterials(currentRecipe) {
      const currentId = this.normalizeId(currentRecipe && currentRecipe.raw_material_id);
      const usedIds = new Set(
        (this.form.recipes || [])
          .filter((r) => r !== currentRecipe)
          .map((r) => this.normalizeId(r && r.raw_material_id))
          .filter((id) => id !== null)
      );

      return this.rawMaterialsList.map((rm) => {
        const rmId = this.normalizeId(rm.id);
        const alreadyRegistered = rmId !== null && rmId !== currentId && usedIds.has(rmId);
        return Object.assign({}, rm, {
          disabled: alreadyRegistered,
          name: alreadyRegistered ? `${rm.name} (Sudah terdaftar)` : rm.name,
        });
      });
    },
    onRecipeMaterialChange(recipe, selectedId) {
      const normSelected = this.normalizeId(selectedId);
      if (normSelected === null) return;

      const existsInOtherRow = (this.form.recipes || []).some(
        (r) => r !== recipe && this.normalizeId(r && r.raw_material_id) === normSelected
      );

      if (existsInOtherRow) {
        const rm = this.findRawMaterial(normSelected);
        const rmName = rm && rm.name ? rm.name : 'Bahan baku ini';
        this.errorMessage = `Validasi gagal: "${rmName}" sudah didaftarkan pada komponen resep.`;
        this.$nextTick(() => {
          recipe.raw_material_id = null;
        });
      } else if (this.errorMessage.includes('sudah didaftarkan pada komponen resep')) {
        this.errorMessage = '';
      }
    },
    getRecipeLineCost(recipe) {
      if (!recipe || !recipe.raw_material_id) return 0;
      const qty = Number(recipe.qty_needed || 0);
      if (Number.isNaN(qty) || qty <= 0) return 0;
      const rm = this.findRawMaterial(recipe.raw_material_id);
      if (!rm) return 0;
      const unitCost = Number(rm.cost_price || 0);
      return unitCost * qty;
    },
    getMaterialCostHint(recipe) {
      const rm = this.findRawMaterial(recipe && recipe.raw_material_id);
      if (!rm) return 'Pilih bahan untuk melihat estimasi biaya';
      const unit = rm.unit || 'unit';
      return `Modal: Rp ${this.formatRupiah(rm.cost_price || 0)} / ${unit}`;
    },
    applyEstimatedHppToCostPrice() {
      if (this.estimatedRecipeHpp > 0) {
        this.form.cost_price = this.estimatedRecipeHpp;
      }
    },
    normalizeId(val) {
      if (val === null || val === undefined || val === '') return null;
      const num = Number(val);
      return Number.isNaN(num) ? String(val) : num;
    },
    extractListPayload(response) {
      if (!response || !response.data) return [];
      if (Array.isArray(response.data.data)) return response.data.data;
      if (Array.isArray(response.data)) return response.data;
      return [];
    },
    getCategoryName(p) {
      if (p.category && typeof p.category === 'object' && p.category.name) {
        return p.category.name;
      }
      if (p.category_name && p.category_name !== 'Umum') {
        return p.category_name;
      }
      const targetId = this.normalizeId(p.category_id);
      if (targetId !== null && this.categoriesList.length > 0) {
        const found = this.categoriesList.find((c) => this.normalizeId(c.id) === targetId);
        if (found) return found.name;
      }
      return p.category_name || '-';
    },
    isCategoryUsedByProducts(cat) {
      const catId = this.normalizeId(cat && cat.id);
      const catName = String((cat && cat.name) || '').trim().toLowerCase();
      const allProds = [
        ...(Array.isArray(this.apiRecords) ? this.apiRecords : []),
        ...(Array.isArray(this.products) ? this.products : []),
      ];

      return allProds.some((p) => {
        const pCatId = this.normalizeId(p.category_id || (p.category && p.category.id));
        if (catId !== null && pCatId !== null && catId === pCatId) {
          return true;
        }
        const pCatName = String(this.getCategoryName(p) || '').trim().toLowerCase();
        return catName !== '' && pCatName === catName;
      });
    },
    async loadCategories() {
      try {
        const response = await apiClient.get('/categories', {
          params: { _t: Date.now() }
        });
        const items = this.extractListPayload(response);
        this.categoriesList = items.map((c) => Object.assign({}, c, {
          id: this.normalizeId(c.id)
        }));
        if (this.categoriesList.length > 0 && !this.form.category_id) {
          this.form.category_id = this.categoriesList[0].id;
        }
      } catch (err) {
        console.error('Gagal memuat kategori:', err);
        this.categoriesList = [];
      }
    },
    async loadRawMaterials() {
      try {
        const response = await apiClient.get('/raw-materials', {
          params: { per_page: 100, _t: Date.now() }
        });
        const items = this.extractListPayload(response);
        this.rawMaterialsList = items.map((rm) => Object.assign({}, rm, {
          id: this.normalizeId(rm.id)
        }));
      } catch (err) {
        console.error('Gagal memuat bahan baku:', err);
        this.rawMaterialsList = [];
      }
    },
    onPerPageChange() {
      this.page = 1;
      if (this.hasApiPaginatedPayload) {
        this.loadProducts();
      }
    },
    onPageChange(nextPage) {
      this.page = nextPage || 1;
      if (this.hasApiPaginatedPayload) {
        this.loadProducts();
      }
    },
    async loadProducts() {
      this.isLoading = true;
      this.errorMessage = '';
      try {
        const res = await apiClient.get('/products', {
          params: {
            page: this.page,
            per_page: this.perPage,
            search: (this.searchQuery || '').trim(),
            _t: Date.now(),
          },
        });

        const body = res && res.data ? res.data : null;
        if (body && Array.isArray(body.data) && body.pagination) {
          this.apiRecords = body.data;
          this.apiPagination = body.pagination;
          this.page = Number(body.pagination.current_page || this.page || 1);
        } else {
          this.apiRecords = [];
          this.apiPagination = null;
          await this.$store.dispatch('fetchPosData');
        }
      } catch (err) {
        if (err && err.response && err.response.status === 401) {
          this.$store.commit('SET_AUTH', { token: null, user: null });
        } else {
          this.errorMessage = 'Gagal memuat data produk dari server.';
        }
      } finally {
        this.isLoading = false;
      }
    },
    openCategoryDialog() {
      this.errorMessage = '';
      this.warningMessage = '';
      this.newCategoryName = '';
      this.dialogCat = true;
    },
    async saveCategory() {
      const name = (this.newCategoryName || '').trim();
      if (!name) return;
      this.isSavingCat = true;
      this.errorMessage = '';
      this.warningMessage = '';
      try {
        await apiClient.post('/categories', { name });
        this.newCategoryName = '';
        await Promise.all([
          this.loadCategories(),
          this.$store.dispatch('fetchPosData'),
        ]);
      } catch (err) {
        this.errorMessage =
          (err && err.response && err.response.data && err.response.data.message) ||
          'Gagal menambah kategori.';
      } finally {
        this.isSavingCat = false;
      }
    },
    async deleteCategory(cat) {
      if (!cat || cat.id === null || cat.id === undefined) return;
      this.errorMessage = '';
      this.warningMessage = '';

      if (this.isCategoryUsedByProducts(cat)) {
        this.warningMessage = `Kategori "${cat.name}" tidak dapat dihapus karena masih digunakan oleh produk.`;
        return;
      }

      this.deletingCategoryId = cat.id;
      try {
        await apiClient.delete(`/categories/${cat.id}`);
        await Promise.all([
          this.loadCategories(),
          this.$store.dispatch('fetchPosData'),
        ]);
        if (this.normalizeId(this.form.category_id) === this.normalizeId(cat.id)) {
          this.form.category_id = this.categoriesList.length > 0 ? this.categoriesList[0].id : null;
        }
      } catch (err) {
        const status = err && err.response ? err.response.status : null;
        const msg = (err && err.response && err.response.data && err.response.data.message) || '';
        if (status === 409 || status === 422 || /digunakan|dipakai|produk|used|in use/i.test(msg)) {
          this.warningMessage = msg || `Kategori "${cat.name}" tidak dapat dihapus karena masih dipakai produk.`;
        } else {
          this.errorMessage = msg || 'Gagal menghapus kategori.';
        }
      } finally {
        this.deletingCategoryId = null;
      }
    },
    openAddDialog() {
      this.isEditMode = false;
      this.editProductId = null;
      this.coverFile = null;
      this.previewCoverUrl = '';
      this.removeCover = false;
      this.errorMessage = '';
      this.recipeSeq = 1;
      const defaultCategoryId = this.categoriesList.length > 0
        ? this.normalizeId(this.categoriesList[0].id)
        : null;
      this.form = {
        sku: '',
        title: '',
        category_id: defaultCategoryId,
        unit: 'pcs',
        product_type: 'retail',
        cost_price: 0,
        price: 0,
        stock: 10,
        recipes: [],
      };
      this.dialogAdd = true;
    },
    async openEditDialog(p) {
      if (this.categoriesList.length === 0) {
        await this.loadCategories();
      }
      if (this.rawMaterialsList.length === 0) {
        await this.loadRawMaterials();
      }

      this.isEditMode = true;
      this.editProductId = p.id;
      this.coverFile = null;
      this.previewCoverUrl = p.cover || '';
      this.removeCover = false;
      this.errorMessage = '';

      const resolvedCategoryId = p.category_id !== null && p.category_id !== undefined
        ? this.normalizeId(p.category_id)
        : (p.category && typeof p.category === 'object' && p.category.id !== undefined
            ? this.normalizeId(p.category.id)
            : null);

      const rawRecipes = Array.isArray(p.recipes) ? p.recipes : [];
      this.recipeSeq = 1;

      const mappedRecipes = rawRecipes
        .map((r, idx) => {
          const orderVal = this.recipeSeq++;
          return {
            _key: `edit-${r.id || idx}-${orderVal}`,
            _order: orderVal,
            raw_material_id: r.raw_material_id !== null && r.raw_material_id !== undefined
              ? this.normalizeId(r.raw_material_id)
              : (r.raw_material && r.raw_material.id !== undefined ? this.normalizeId(r.raw_material.id) : null),
            qty_needed: Number(r.qty_needed || 0)
          };
        })
        .sort((a, b) => Number(b._order || 0) - Number(a._order || 0));

      this.form = {
        sku: p.sku || '',
        title: p.title || '',
        category_id: resolvedCategoryId,
        unit: p.unit || 'pcs',
        product_type: p.product_type || 'retail',
        cost_price: Number(p.cost_price || 0),
        price: Number(p.price || 0),
        stock: Number(p.stock || 0),
        recipes: mappedRecipes
      };
      this.dialogAdd = true;
    },
    previewCoverImage(file) {
      this.previewCoverUrl = '';
      if (!file) return;
      this.removeCover = false;
      const reader = new FileReader();
      reader.onload = (e) => {
        this.previewCoverUrl = e.target.result || '';
      };
      reader.readAsDataURL(file);
    },
    clearCoverImage() {
      this.coverFile = null;
      this.previewCoverUrl = '';
      this.removeCover = true;
    },
    addRecipeRow() {
      const nextOrder = this.recipeSeq++;
      this.form.recipes.unshift({
        _key: `new-${nextOrder}-${Date.now()}`,
        _order: nextOrder,
        raw_material_id: null,
        qty_needed: 1,
      });
    },
    removeRecipeRow(targetRecipe) {
      const idx = this.form.recipes.indexOf(targetRecipe);
      if (idx !== -1) {
        this.form.recipes.splice(idx, 1);
      }
      if (!this.hasDuplicateRecipeMaterial && this.errorMessage.includes('sudah didaftarkan pada komponen resep')) {
        this.errorMessage = '';
      }
    },
    buildProductPayload() {
      const cleanRecipes = (this.form.recipes || []).map((r) => ({
        raw_material_id: r.raw_material_id,
        qty_needed: Number(r.qty_needed || 0),
      }));

      if (this.coverFile || this.removeCover) {
        const fd = new FormData();
        fd.append('sku', (this.form.sku || '').trim());
        fd.append('title', (this.form.title || '').trim());
        fd.append('category_id', this.form.category_id);
        fd.append('unit', this.form.unit || 'pcs');
        fd.append('product_type', this.form.product_type || 'retail');
        fd.append('cost_price', Number(this.form.cost_price || 0));
        fd.append('price', Number(this.form.price || 0));
        fd.append('stock', this.form.product_type === 'retail' ? Number(this.form.stock || 0) : 0);
        if (this.form.product_type === 'resep') {
          fd.append('recipes', JSON.stringify(cleanRecipes));
        }
        if (this.coverFile) {
          fd.append('cover', this.coverFile);
        } else if (this.removeCover) {
          fd.append('remove_cover', 1);
        }
        if (this.isEditMode) {
          fd.append('_method', 'PUT');
        }
        return { payload: fd, isMultipart: true };
      }

      const jsonPayload = {
        sku: (this.form.sku || '').trim() || null,
        title: (this.form.title || '').trim(),
        category_id: this.form.category_id,
        unit: this.form.unit || 'pcs',
        product_type: this.form.product_type || 'retail',
        cost_price: Number(this.form.cost_price || 0),
        price: Number(this.form.price || 0),
        stock: this.form.product_type === 'retail' ? Number(this.form.stock || 0) : 0,
        recipes: this.form.product_type === 'resep' ? cleanRecipes : [],
      };

      if (this.isEditMode) {
        jsonPayload._method = 'PUT';
      }

      return {
        payload: jsonPayload,
        isMultipart: false,
      };
    },
    async submitProductForm() {
      this.errorMessage = '';

      if (this.form.product_type === 'resep' && this.hasDuplicateRecipeMaterial) {
        this.errorMessage = `Validasi gagal: bahan baku "${this.duplicateRecipeNames.join(', ')}" sudah didaftarkan lebih dari sekali.`;
        return;
      }

      if (!this.isProductFormValid) {
        this.errorMessage = 'Lengkapi data produk dan takaran bahan baku resep terlebih dahulu.';
        return;
      }

      this.isSaving = true;
      try {
        const { payload, isMultipart } = this.buildProductPayload();
        const config = isMultipart
          ? { headers: { 'Content-Type': 'multipart/form-data' } }
          : undefined;

        if (this.isEditMode && this.editProductId) {
          try {
            await apiClient.post(`/products/${this.editProductId}`, payload, config);
          } catch (postErr) {
            const status = postErr && postErr.response ? postErr.response.status : null;
            if (status === 405 && !isMultipart) {
              await apiClient.put(`/products/${this.editProductId}`, payload, config);
            } else {
              throw postErr;
            }
          }
        } else {
          await apiClient.post('/products', payload, config);
        }

        this.dialogAdd = false;
        await Promise.all([
          this.loadProducts(),
          this.$store.dispatch('fetchPosData'),
        ]);
      } catch (err) {
        this.errorMessage =
          (err && err.response && err.response.data && err.response.data.message) ||
          'Gagal menyimpan produk.';
      } finally {
        this.isSaving = false;
      }
    },
    async deleteProduct(id) {
      if (!id) return;
      this.errorMessage = '';
      this.deletingId = id;
      try {
        await apiClient.delete(`/products/${id}`);
        await Promise.all([
          this.loadProducts(),
          this.$store.dispatch('fetchPosData'),
        ]);
      } catch (err) {
        this.errorMessage =
          (err && err.response && err.response.data && err.response.data.message) ||
          'Gagal menghapus produk.';
      } finally {
        this.deletingId = null;
      }
    },
    openOpname(p) {
      this.errorMessage = '';
      this.opnameTarget = p;
      this.actualStock = Number(p.stock || 0);
      this.dialogOpname = true;
    },
    async saveOpname() {
      if (!this.opnameTarget) return;
      this.isSavingOpname = true;
      this.errorMessage = '';
      try {
        const isRm = this.opnameTarget.source_type === 'raw_material';
        const targetId = isRm
          ? (this.opnameTarget.raw_material_id || this.opnameTarget.id)
          : this.opnameTarget.id;

        if (isRm) {
          await apiClient.post(`/raw-materials/${targetId}/opname`, {
            actual_stock: Number(this.actualStock || 0),
          });
        } else {
          await apiClient.post(`/products/${targetId}/opname`, {
            actual_stock: Number(this.actualStock || 0),
          });
        }

        this.dialogOpname = false;
        await Promise.all([
          this.loadProducts(),
          this.$store.dispatch('fetchPosData'),
        ]);
      } catch (err) {
        this.errorMessage =
          (err && err.response && err.response.data && err.response.data.message) ||
          'Gagal melakukan stok opname.';
      } finally {
        this.isSavingOpname = false;
      }
    },
  },
};
</script>

<style scoped>
.tabular-num {
  font-variant-numeric: tabular-nums;
}
.border-top {
  border-top: 1px solid rgba(0, 0, 0, 0.08);
}
</style>