<template>
  <v-container fluid class="pa-3 pa-md-5">
    <div class="d-flex flex-wrap justify-space-between align-center mb-4">
      <div class="mb-2 mb-md-0">
        <h1 class="headline font-weight-bold">Cashflow</h1>
        <div class="caption grey--text text--darken-1">
          Pantau uang riil (Cash &amp; Rekening) dari penjualan bersih, catatan kas, dan alokasi Dana CSR.
        </div>
      </div>
      <div class="d-flex flex-wrap align-center">
        <v-btn
          color="purple darken-2"
          outlined
          rounded
          class="mr-2 mb-2 mb-sm-0"
          @click="openCsrDisburseDialog"
        >
          <v-icon left small>mdi-hand-heart-outline</v-icon> Salurkan CSR
        </v-btn>
        <v-btn color="#0f4c3a" dark rounded depressed @click="openAddDialog">
          <v-icon left small>mdi-plus</v-icon> Catat Kas
        </v-btn>
      </div>
    </div>

    <!-- Filter Rentang Tanggal -->
    <v-card flat outlined class="pa-3 rounded-xl mb-4" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap align-center">
        <span class="caption font-weight-bold grey--text mr-2 mb-2 mb-sm-0">Rentang Tanggal:</span>
        <v-text-field
          v-model="startDate"
          type="date"
          label="Dari Tanggal"
          outlined
          dense
          hide-details
          class="rounded-lg mr-2 mb-2 mb-sm-0"
          style="width: 165px;"
        ></v-text-field>
        <v-text-field
          v-model="endDate"
          type="date"
          label="Sampai Tanggal"
          outlined
          dense
          hide-details
          class="rounded-lg mr-2 mb-2 mb-sm-0"
          style="width: 165px;"
        ></v-text-field>
        <v-btn
          color="#0f4c3a"
          dark
          small
          depressed
          class="rounded-lg mr-2 mb-2 mb-sm-0"
          @click="applyDateRangeFilter"
        >
          <v-icon left small>mdi-filter-variant</v-icon> Filter Rentang Tanggal
        </v-btn>
        <v-btn
          v-if="hasAppliedDateRange || startDate || endDate"
          outlined
          small
          color="grey darken-2"
          class="rounded-lg mb-2 mb-sm-0"
          @click="resetDateRangeFilter"
        >
          <v-icon left small>mdi-refresh</v-icon> Semua Data
        </v-btn>
      </div>
    </v-card>

    <v-alert v-if="errorMessage && !dialog" type="error" dense outlined class="rounded-lg mb-4">
      {{ errorMessage }}
    </v-alert>

    <!-- Kartu Kas Utama -->
    <v-row class="mb-3">
      <v-col cols="12" md="4">
        <v-card flat outlined class="pa-4 rounded-xl h-100" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">KAS MASUK (BERSIH)</div>
          <div class="headline font-weight-bold green--text text--darken-3 mt-1 tabular-num">
            Rp {{ totalIn.toLocaleString('id-ID') }}
          </div>
        </v-card>
      </v-col>
      <v-col cols="12" md="4">
        <v-card flat outlined class="pa-4 rounded-xl h-100" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">KAS KELUAR</div>
          <div class="headline font-weight-bold red--text mt-1 tabular-num">
            Rp {{ totalOut.toLocaleString('id-ID') }}
          </div>
        </v-card>
      </v-col>
      <v-col cols="12" md="4">
        <v-card flat outlined class="pa-4 rounded-xl h-100" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">
            {{ hasAppliedDateRange ? 'SALDO RENTANG TANGGAL (UANG RIIL)' : 'SALDO KESELURUHAN (UANG RIIL)' }}
          </div>
          <div class="headline font-weight-bold teal--text text--darken-4 mt-1 tabular-num">
            Rp {{ netBalance.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-2 d-flex justify-space-between tabular-num">
            <span>Cash: Rp {{ cashBalance.toLocaleString('id-ID') }}</span>
            <span>Rekening: Rp {{ bankBalance.toLocaleString('id-ID') }}</span>
          </div>
        </v-card>
      </v-col>
    </v-row>

    <!-- Kartu Dana CSR (% Net Keuntungan) -->
    <v-row class="mb-4">
      <v-col cols="12" md="4">
        <v-card flat outlined class="pa-4 rounded-xl h-100" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">DANA CSR TERKUMPUL</div>
          <div class="title font-weight-bold purple--text text--lighten-2 mt-1 tabular-num">
            Rp {{ csrCollected.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-1">Dari % net keuntungan order lunas</div>
        </v-card>
      </v-col>
      <v-col cols="12" md="4">
        <v-card flat outlined class="pa-4 rounded-xl h-100" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">DANA CSR TERSALURKAN</div>
          <div class="title font-weight-bold orange--text text--lighten-2 mt-1 tabular-num">
            Rp {{ csrDisbursed.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-1">Kas keluar kategori Dana CSR</div>
        </v-card>
      </v-col>
      <v-col cols="12" md="4">
        <v-card flat outlined class="pa-4 rounded-xl h-100" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">SISA SALDO DANA CSR</div>
          <div class="title font-weight-bold teal--text text--lighten-2 mt-1 tabular-num">
            Rp {{ csrRemaining.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-1">Akumulasi tersedia untuk disalurkan</div>
        </v-card>
      </v-col>
    </v-row>

    <!-- Filter Sumber Dana & Jenis Kas -->
    <div class="d-flex flex-wrap justify-space-between align-center mb-3">
      <v-btn-toggle v-model="sourceFilter" mandatory dense color="#0f4c3a" class="rounded-lg mb-2 mb-sm-0">
        <v-btn value="ALL" small>Semua Dana</v-btn>
        <v-btn value="CASH" small><v-icon left x-small>mdi-cash</v-icon> Cash</v-btn>
        <v-btn value="REKENING" small><v-icon left x-small>mdi-bank-outline</v-icon> Rekening</v-btn>
      </v-btn-toggle>

      <v-btn-toggle v-model="typeFilter" mandatory dense color="#0f4c3a" class="rounded-lg">
        <v-btn value="ALL" small>Semua</v-btn>
        <v-btn value="IN" small>Masuk</v-btn>
        <v-btn value="OUT" small>Keluar</v-btn>
      </v-btn-toggle>
    </div>

    <v-card flat outlined class="rounded-xl overflow-hidden" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div v-if="isLoading" class="text-center py-8">
        <v-progress-circular indeterminate color="#0f4c3a"></v-progress-circular>
        <div class="caption grey--text mt-2">Memuat data cashflow...</div>
      </div>

      <div v-else style="overflow-x: auto;">
        <v-simple-table style="min-width: 650px;">
          <thead>
            <tr>
              <th>Tanggal</th>
              <th>Kategori</th>
              <th>Keterangan</th>
              <th class="text-right">Nominal</th>
              <th class="text-right">Aksi</th>
            </tr>
          </thead>
          <tbody>
            <tr v-if="displayedCashflows.length === 0">
              <td colspan="5" class="text-center py-8 grey--text">
                Belum ada catatan kas yang sesuai dengan filter saat ini.
              </td>
            </tr>
            <tr v-for="(item, idx) in displayedCashflows" :key="item.id || idx">
              <td class="tabular-num">{{ formatDate(item.transaction_date || item.created_at) }}</td>
              <td>
                <span>{{ item.category || '-' }}</span>
                <v-chip
                  x-small
                  class="ml-2 font-weight-bold"
                  :color="detectSource(item) === 'CASH' ? 'amber lighten-4' : 'blue lighten-5'"
                  :text-color="detectSource(item) === 'CASH' ? 'amber darken-4' : 'blue darken-3'"
                >
                  {{ detectSource(item) === 'CASH' ? 'Cash' : 'Rekening' }}
                </v-chip>
              </td>
              <td>{{ item.description || '-' }}</td>
              <td
                class="text-right font-weight-bold tabular-num"
                :class="item.type === 'IN' ? 'green--text' : 'red--text'"
              >
                {{ item.type === 'IN' ? '+' : '-' }} Rp {{ Number(item.amount || 0).toLocaleString('id-ID') }}
              </td>
              <td class="text-right">
                <v-btn
                  icon
                  x-small
                  color="red"
                  :loading="deletingId === item.id"
                  @click="deleteRecord(item.id)"
                >
                  <v-icon small>mdi-delete-outline</v-icon>
                </v-btn>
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

    <v-dialog v-model="dialog" max-width="420" persistent>
      <v-card class="rounded-xl pa-5" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
        <div class="d-flex justify-space-between align-center mb-3">
          <h3 class="headline font-weight-bold">
            {{ isCsrDisburseMode ? 'Salurkan Dana CSR' : 'Catat Kas' }}
          </h3>
          <v-btn icon small :disabled="isSaving" @click="dialog = false"><v-icon>mdi-close</v-icon></v-btn>
        </div>

        <v-alert v-if="isCsrDisburseMode" type="info" dense outlined class="rounded-lg mb-3">
          Jenis transaksi dikunci sebagai <strong>Kas Keluar (Penyaluran CSR)</strong>. Sisa saldo Dana CSR tersedia: <strong>Rp {{ csrRemaining.toLocaleString('id-ID') }}</strong>
        </v-alert>

        <v-alert v-if="errorMessage" type="error" dense outlined class="rounded-lg mb-3">
          {{ errorMessage }}
        </v-alert>

        <v-btn-toggle
          v-if="!isCsrDisburseMode"
          v-model="form.type"
          mandatory
          color="#0f4c3a"
          class="d-flex mb-3"
        >
          <v-btn value="IN" class="flex-grow-1">Kas Masuk</v-btn>
          <v-btn value="OUT" class="flex-grow-1">Kas Keluar</v-btn>
        </v-btn-toggle>

        <div class="caption font-weight-bold mb-1">Sumber Dana Riil:</div>
        <v-btn-toggle v-model="form.source" mandatory color="#0f4c3a" class="d-flex mb-3">
          <v-btn value="CASH" class="flex-grow-1"><v-icon left small>mdi-cash</v-icon> Cash</v-btn>
          <v-btn value="REKENING" class="flex-grow-1"><v-icon left small>mdi-bank-outline</v-icon> Rekening</v-btn>
        </v-btn-toggle>

        <v-text-field
          v-model="form.transaction_date"
          label="Tanggal"
          type="date"
          outlined
          dense
          class="rounded-lg"
        ></v-text-field>
        <v-text-field
          v-model="form.category"
          label="Kategori"
          placeholder="Misal: Belanja Operasional, Tambah Modal, Dana CSR"
          :readonly="isCsrDisburseMode"
          outlined
          dense
          maxlength="100"
          class="rounded-lg"
        ></v-text-field>
        <v-text-field
          v-model.number="form.amount"
          label="Nominal (Rp)"
          type="number"
          min="0"
          outlined
          dense
          class="rounded-lg"
        ></v-text-field>
        <v-text-field
          v-model="form.description"
          label="Keterangan"
          placeholder="Contoh: Bantuan sosial / kegiatan lingkungan..."
          outlined
          dense
          class="rounded-lg"
        ></v-text-field>

        <v-btn
          block
          color="#0f4c3a"
          dark
          rounded
          depressed
          :loading="isSaving"
          :disabled="!activeCategory || !activeCategory.trim() || Number(form.amount) <= 0"
          @click="saveRecord"
        >
          Simpan
        </v-btn>
      </v-card>
    </v-dialog>
  </v-container>
</template>

<script>
import { mapGetters } from 'vuex';
import apiClient from '@/services/api';

function getLocalDateString(dateObj = new Date()) {
  const year = dateObj.getFullYear();
  const month = String(dateObj.getMonth() + 1).padStart(2, '0');
  const day = String(dateObj.getDate()).padStart(2, '0');
  return `${year}-${month}-${day}`;
}

function defaultForm() {
  return {
    type: 'OUT',
    source: 'CASH',
    transaction_date: getLocalDateString(),
    category: '',
    amount: 0,
    description: '',
  };
}

export default {
  name: 'CashflowView',
  data: () => ({
    startDate: '',
    endDate: '',
    appliedStartDate: '',
    appliedEndDate: '',
    sourceFilter: 'ALL',
    typeFilter: 'ALL',
    page: 1,
    perPage: 10,
    allRecords: [],
    hasLoadedAll: false,
    apiSummary: null,
    dialog: false,
    isCsrDisburseMode: false,
    isLoading: false,
    isSaving: false,
    deletingId: null,
    errorMessage: '',
    form: defaultForm(),
  }),
  computed: {
    ...mapGetters(['cashflows', 'cashflowSummary']),
    hasAppliedDateRange() {
      return Boolean(this.appliedStartDate || this.appliedEndDate);
    },
    activeCategory() {
      return this.isCsrDisburseMode ? 'Dana CSR' : (this.form.category || '');
    },
    sourceCashflowList() {
      const base = this.hasLoadedAll
        ? this.allRecords
        : (Array.isArray(this.cashflows) ? this.cashflows : []);
      return this.sortDescending(base);
    },
    filteredCashflows() {
      return this.sourceCashflowList.filter((item) => {
        const rawDate = this.formatDate(item.transaction_date || item.created_at);
        if (this.appliedStartDate && rawDate !== '-' && rawDate < this.appliedStartDate) {
          return false;
        }
        if (this.appliedEndDate && rawDate !== '-' && rawDate > this.appliedEndDate) {
          return false;
        }
        if (this.typeFilter !== 'ALL' && item.type !== this.typeFilter) {
          return false;
        }
        if (this.sourceFilter !== 'ALL' && this.detectSource(item) !== this.sourceFilter) {
          return false;
        }
        return true;
      });
    },
    totalIn() {
      if (!this.hasAppliedDateRange && this.typeFilter === 'ALL' && this.sourceFilter === 'ALL') {
        const sumObj = this.apiSummary || this.cashflowSummary;
        if (sumObj && sumObj.in !== undefined) {
          return Number(sumObj.in || 0);
        }
      }
      return this.filteredCashflows
        .filter((r) => r.type === 'IN')
        .reduce((s, r) => s + Number(r.amount || 0), 0);
    },
    totalOut() {
      if (!this.hasAppliedDateRange && this.typeFilter === 'ALL' && this.sourceFilter === 'ALL') {
        const sumObj = this.apiSummary || this.cashflowSummary;
        if (sumObj && sumObj.out !== undefined) {
          return Number(sumObj.out || 0);
        }
      }
      return this.filteredCashflows
        .filter((r) => r.type === 'OUT')
        .reduce((s, r) => s + Number(r.amount || 0), 0);
    },
    netBalance() {
      return this.totalIn - this.totalOut;
    },
    cashBalance() {
      return this.filteredCashflows
        .filter((r) => this.detectSource(r) === 'CASH')
        .reduce((sum, r) => sum + (r.type === 'IN' ? Number(r.amount || 0) : -Number(r.amount || 0)), 0);
    },
    bankBalance() {
      return this.filteredCashflows
        .filter((r) => this.detectSource(r) === 'REKENING')
        .reduce((sum, r) => sum + (r.type === 'IN' ? Number(r.amount || 0) : -Number(r.amount || 0)), 0);
    },
    csrCollected() {
      if (!this.hasAppliedDateRange && this.apiSummary && this.apiSummary.csr_collected !== undefined) {
        return Number(this.apiSummary.csr_collected || 0);
      }
      return 0;
    },
    csrDisbursed() {
      return this.filteredCashflows
        .filter((r) => r.type === 'OUT' && String(r.category || '').trim().toLowerCase() === 'dana csr')
        .reduce((s, r) => s + Number(r.amount || 0), 0);
    },
    csrRemaining() {
      if (!this.hasAppliedDateRange && this.apiSummary && this.apiSummary.csr_remaining !== undefined) {
        return Number(this.apiSummary.csr_remaining || 0);
      }
      return Math.max(0, this.csrCollected - this.csrDisbursed);
    },
    effectiveTotal() {
      return this.filteredCashflows.length;
    },
    effectiveLastPage() {
      return Math.max(1, Math.ceil(this.effectiveTotal / this.perPage));
    },
    displayedCashflows() {
      const safePage = Math.min(Math.max(1, this.page), this.effectiveLastPage);
      const start = (safePage - 1) * this.perPage;
      return this.filteredCashflows.slice(start, start + this.perPage);
    },
    rangeText() {
      if (this.effectiveTotal === 0 || this.displayedCashflows.length === 0) {
        return '0–0';
      }
      const safePage = Math.min(Math.max(1, this.page), this.effectiveLastPage);
      const start = (safePage - 1) * this.perPage + 1;
      const end = Math.min(this.effectiveTotal, start + this.displayedCashflows.length - 1);
      return `${start}–${end}`;
    },
  },
  watch: {
    sourceFilter() {
      this.page = 1;
    },
    typeFilter() {
      this.page = 1;
    },
  },
  async created() {
    await this.loadAllCashflows();
  },
  methods: {
    applyDateRangeFilter() {
      if (this.startDate && this.endDate && this.startDate > this.endDate) {
        this.appliedStartDate = this.endDate;
        this.appliedEndDate = this.startDate;
      } else {
        this.appliedStartDate = this.startDate || '';
        this.appliedEndDate = this.endDate || '';
      }
      this.page = 1;
    },
    resetDateRangeFilter() {
      this.startDate = '';
      this.endDate = '';
      this.appliedStartDate = '';
      this.appliedEndDate = '';
      this.page = 1;
    },
    sortDescending(list) {
      return [...list].sort((a, b) => {
        const dateA = String(a.transaction_date || a.created_at || '').slice(0, 10);
        const dateB = String(b.transaction_date || b.created_at || '').slice(0, 10);
        if (dateA !== dateB) {
          return dateB.localeCompare(dateA);
        }
        const createdA = String(a.created_at || '');
        const createdB = String(b.created_at || '');
        if (createdA !== createdB) {
          return createdB.localeCompare(createdA);
        }
        return Number(b.id || 0) - Number(a.id || 0);
      });
    },
    detectSource(item) {
      const text = `${item.category || ''} ${item.description || ''} ${item.payment_method || ''}`.toLowerCase();
      if (text.includes('cash') || text.includes('tunai')) {
        return 'CASH';
      }
      if (
        text.includes('qris') ||
        text.includes('card') ||
        text.includes('transfer') ||
        text.includes('rekening') ||
        text.includes('bank') ||
        text.includes('shopee') ||
        text.includes('tokopedia')
      ) {
        return 'REKENING';
      }
      return 'CASH';
    },
    formatDate(raw) {
      if (!raw) return '-';
      return String(raw).slice(0, 10);
    },
    openAddDialog() {
      this.errorMessage = '';
      this.isCsrDisburseMode = false;
      this.form = defaultForm();
      this.dialog = true;
    },
    openCsrDisburseDialog() {
      this.errorMessage = '';
      this.isCsrDisburseMode = true;
      this.form = {
        ...defaultForm(),
        type: 'OUT',
        category: 'Dana CSR',
        amount: 0,
      };
      this.dialog = true;
    },
    onPerPageChange() {
      this.page = 1;
    },
    onPageChange(nextPage) {
      this.page = nextPage || 1;
    },
    extractRecordsAndMeta(resData) {
      if (!resData) return null;
      if (Array.isArray(resData)) {
        return { records: resData, summary: null, lastPage: 1 };
      }
      const d1 = resData.data;
      if (d1 && Array.isArray(d1.records)) {
        const pag = d1.pagination || {};
        return {
          records: d1.records,
          summary: d1.summary || resData.summary || null,
          lastPage: Number(pag.last_page || 1),
        };
      }
      if (d1 && Array.isArray(d1.data)) {
        return {
          records: d1.data,
          summary: d1.summary || resData.summary || null,
          lastPage: Number(d1.last_page || 1),
        };
      }
      if (Array.isArray(d1)) {
        return { records: d1, summary: resData.summary || null, lastPage: 1 };
      }
      if (Array.isArray(resData.records)) {
        const pag = resData.pagination || {};
        return {
          records: resData.records,
          summary: resData.summary || null,
          lastPage: Number(pag.last_page || 1),
        };
      }
      return null;
    },
    async loadAllCashflows() {
      this.isLoading = true;
      this.errorMessage = '';
      try {
        let currentPage = 1;
        let lastPage = 1;
        const collected = [];
        let latestSummary = null;
        let gotResponse = false;

        while (currentPage <= lastPage && currentPage <= 200) {
          const res = await apiClient.get('/cashflows', {
            params: { page: currentPage, per_page: 50 },
          });
          const parsed = this.extractRecordsAndMeta(res ? res.data : null);
          if (!parsed) break;

          gotResponse = true;
          if (parsed.summary) latestSummary = parsed.summary;
          if (parsed.records.length === 0) break;

          collected.push(...parsed.records);
          lastPage = Math.max(1, Number(parsed.lastPage || 1));
          currentPage += 1;
        }

        if (gotResponse) {
          const uniqueMap = new Map();
          collected.forEach((item, idx) => {
            const key = item && item.id !== undefined && item.id !== null ? `id_${item.id}` : `idx_${idx}`;
            uniqueMap.set(key, item);
          });
          this.allRecords = Array.from(uniqueMap.values());
          this.apiSummary = latestSummary;
          this.hasLoadedAll = true;
        } else if (this.$store && this.$store._actions && this.$store._actions.fetchCashflows) {
          await this.$store.dispatch('fetchCashflows');
          this.hasLoadedAll = false;
        }
      } catch (err) {
        if (err && err.response && err.response.status === 401) {
          this.$store.commit('SET_AUTH', { token: null, user: null });
        } else {
          this.errorMessage = 'Gagal memuat data cashflow dari server.';
        }
      } finally {
        this.isLoading = false;
      }
    },
    async saveRecord() {
      this.isSaving = true;
      this.errorMessage = '';
      try {
        const typeToSave = this.isCsrDisburseMode ? 'OUT' : this.form.type;
        const categoryToSave = this.isCsrDisburseMode ? 'Dana CSR' : this.form.category.trim();
        const sourceLabel = this.form.source === 'REKENING' ? 'Rekening' : 'Cash';
        const rawDesc = (this.form.description || '').trim();
        const finalDesc = rawDesc
          ? `[${sourceLabel}] ${rawDesc}`
          : (this.isCsrDisburseMode
              ? `[${sourceLabel}] Penyaluran Dana CSR`
              : `[${sourceLabel}] Catatan kas manual`);

        const payload = {
          type: typeToSave,
          transaction_date: this.form.transaction_date || getLocalDateString(),
          category: categoryToSave,
          amount: Number(this.form.amount),
          description: finalDesc,
        };

        await apiClient.post('/cashflows', payload);
        this.page = 1;
        await this.loadAllCashflows();

        this.dialog = false;
        this.isCsrDisburseMode = false;
        this.form = defaultForm();
      } catch (err) {
        if (err && err.response && err.response.data && err.response.data.errors) {
          const errs = err.response.data.errors;
          this.errorMessage = Object.values(errs).flat().join(', ');
        } else {
          this.errorMessage = (err && err.response && err.response.data && err.response.data.message) || 'Gagal menyimpan catatan kas.';
        }
      } finally {
        this.isSaving = false;
      }
    },
    async deleteRecord(id) {
      this.deletingId = id;
      this.errorMessage = '';
      try {
        await apiClient.delete(`/cashflows/${id}`);
        await this.loadAllCashflows();
      } catch (err) {
        this.errorMessage = 'Gagal menghapus catatan kas dari server.';
      } finally {
        this.deletingId = null;
      }
    },
  },
};
</script>

<style scoped>
.tabular-num {
  font-variant-numeric: tabular-nums;
}
</style>
