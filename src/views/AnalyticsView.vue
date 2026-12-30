<template>
  <v-container fluid class="pa-3 pa-md-5 analytics-page">
    <!-- Header -->
    <div class="d-flex flex-wrap justify-space-between align-center mb-4 anim-fade-down">
      <div class="mb-2 mb-md-0">
        <h1 class="headline font-weight-bold">Analitik &amp; Performa Bisnis</h1>
        <div class="caption grey--text text--darken-1">
          Evaluasi tren penjualan bersih, net profit (setelah tax &amp; HPP), pertumbuhan usaha, jam sibuk, valuasi stok, dan peringatan stok.
        </div>
      </div>
      <div class="d-flex flex-wrap align-center">
        <v-select
          v-model="selectedYear"
          :items="yearOptions"
          outlined
          dense
          hide-details
          class="rounded-lg mr-2 mb-2 mb-sm-0"
          :color="$vuetify.theme.dark ? 'white' : '#0f4c3a'"
          style="width: 105px;"
          @change="loadAnalyticsData"
        ></v-select>
        <v-select
          v-model="period"
          :items="['7 hari', '30 hari', '90 hari', '365 hari']"
          outlined
          dense
          hide-details
          class="rounded-lg mr-2 mb-2 mb-sm-0"
          :color="$vuetify.theme.dark ? 'white' : '#0f4c3a'"
          style="width: 115px;"
          @change="loadAnalyticsData"
        ></v-select>
        <v-btn icon outlined class="rounded-lg" :loading="isLoading" @click="loadAnalyticsData">
          <v-icon small :class="{ 'spin-refresh': isLoading }">mdi-refresh</v-icon>
        </v-btn>
      </div>
    </div>

    <transition name="slide-fade">
      <v-alert v-if="errorMessage" type="error" dense outlined class="rounded-lg mb-4">
        {{ errorMessage }}
      </v-alert>
    </transition>

    <!-- Ikhtisar Toko Real-Time -->
    <v-card color="#0f4c3a" dark class="rounded-xl pa-4 pa-md-5 mb-5 hero-card anim-fade-up" flat>
      <div class="d-flex justify-space-between align-center mb-4">
        <h3 class="subtitle-1 font-weight-bold mb-0">Ikhtisar Hari Ini</h3>
        <div class="d-flex align-center">
          <span class="live-dot mr-2"></span>
          <span class="caption amber--text font-weight-bold">REAL-TIME</span>
        </div>
      </div>
      <v-row>
        <v-col cols="12" md="4" class="py-2 py-md-3">
          <v-sheet color="#1d5b49" class="pa-4 rounded-xl stat-tile">
            <div class="caption grey--text text--lighten-2">PENDAPATAN HARI INI</div>
            <div class="display-1 font-weight-bold amber--text mt-2 tabular-num">
              Rp {{ animatedTodayRevenue.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text text--lighten-3 mt-1">{{ todayData.orders }} pesanan selesai</div>
          </v-sheet>
        </v-col>
        <v-col cols="12" md="4" class="py-2 py-md-3">
          <v-sheet color="#1d5b49" class="pa-4 rounded-xl stat-tile">
            <div class="caption grey--text text--lighten-2">TOTAL PESANAN ({{ period.toUpperCase() }})</div>
            <div class="display-1 font-weight-bold amber--text mt-2 tabular-num">
              {{ animatedTransactions }}
            </div>
            <div
              class="caption mt-1"
              :class="kpiData.transactions_growth >= 0 ? 'green--text text--lighten-3' : 'red--text text--lighten-3'"
            >
              {{ kpiData.transactions_growth >= 0 ? '▲' : '▼' }} {{ Math.abs(kpiData.transactions_growth) }}% vs periode lalu
            </div>
          </v-sheet>
        </v-col>
        <v-col cols="12" md="4" class="py-2 py-md-3">
          <v-sheet color="#1d5b49" class="pa-4 rounded-xl stat-tile">
            <div class="caption grey--text text--lighten-2">RATA-RATA KERANJANG (AOV)</div>
            <div class="display-1 font-weight-bold amber--text mt-2 tabular-num">
              Rp {{ animatedAvgTransaction.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text text--lighten-3 mt-1">
              Hari ini: Rp {{ todayData.avg_basket.toLocaleString('id-ID') }}
            </div>
          </v-sheet>
        </v-col>
      </v-row>
    </v-card>

    <!-- 4 KPI Cards dengan Indikator Pertumbuhan -->
    <v-row class="mb-3">
      <v-col cols="12" sm="6" md="3" class="mb-3 mb-md-0 anim-stagger" style="--stagger: 1;">
        <v-card flat outlined class="pa-4 rounded-xl h-100 kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="d-flex justify-space-between align-center">
            <span class="caption grey--text font-weight-bold">PENJUALAN BERSIH</span>
            <v-chip
              x-small
              :color="$vuetify.theme.dark ? (kpiData.net_sales_growth >= 0 ? 'green darken-4' : 'red darken-4') : (kpiData.net_sales_growth >= 0 ? 'green lighten-5' : 'red lighten-5')"
              :class="$vuetify.theme.dark ? (kpiData.net_sales_growth >= 0 ? 'green--text text--lighten-3' : 'red--text text--lighten-3') : (kpiData.net_sales_growth >= 0 ? 'green--text' : 'red--text')"
              class="font-weight-bold"
            >
              {{ kpiData.net_sales_growth >= 0 ? '+' : '' }}{{ kpiData.net_sales_growth }}%
            </v-chip>
          </div>
          <div class="headline font-weight-bold mt-2 tabular-num">
            Rp {{ animatedNetSales.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-1">
            Bebas tax · Potongan/Pajak: Rp {{ kpiData.total_tax_deduction.toLocaleString('id-ID') }}
          </div>
        </v-card>
      </v-col>

      <v-col cols="12" sm="6" md="3" class="mb-3 mb-md-0 anim-stagger" style="--stagger: 2;">
        <v-card flat outlined class="pa-4 rounded-xl h-100 kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">HARGA POKOK (HPP)</div>
          <div class="headline font-weight-bold mt-2 tabular-num">
            Rp {{ animatedHpp.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-1">{{ kpiData.items_sold }} item terjual</div>
        </v-card>
      </v-col>

      <v-col cols="12" sm="6" md="3" class="mb-3 mb-md-0 anim-stagger" style="--stagger: 3;">
        <v-card flat outlined class="pa-4 rounded-xl h-100 kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="d-flex justify-space-between align-center">
            <span class="caption grey--text font-weight-bold">NET PROFIT PENJUALAN</span>
            <v-chip
              x-small
              :color="$vuetify.theme.dark ? (kpiData.profit_growth >= 0 ? 'green darken-4' : 'red darken-4') : (kpiData.profit_growth >= 0 ? 'green lighten-5' : 'red lighten-5')"
              :class="$vuetify.theme.dark ? (kpiData.profit_growth >= 0 ? 'green--text text--lighten-3' : 'red--text text--lighten-3') : (kpiData.profit_growth >= 0 ? 'green--text' : 'red--text')"
              class="font-weight-bold"
            >
              {{ kpiData.profit_growth >= 0 ? '+' : '' }}{{ kpiData.profit_growth }}%
            </v-chip>
          </div>
          <div class="headline font-weight-bold teal--text text--lighten-2 mt-2 tabular-num">
            Rp {{ animatedGrossProfit.toLocaleString('id-ID') }}
          </div>
          <div class="caption grey--text mt-1">Harga jual bersih dipotong tax &amp; HPP</div>
        </v-card>
      </v-col>

      <v-col cols="12" sm="6" md="3" class="mb-3 mb-md-0 anim-stagger" style="--stagger: 4;">
        <v-card flat outlined class="pa-4 rounded-xl h-100 kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="caption grey--text font-weight-bold">NET MARGIN</div>
          <div
            class="headline font-weight-bold mt-2 tabular-num"
            :class="kpiData.margin_percent >= 30 ? 'teal--text text--lighten-2' : 'orange--text text--lighten-2'"
          >
            {{ kpiData.margin_percent }}%
          </div>
          <div class="caption grey--text mt-1">Target sehat F&amp;B/Retail: &ge; 30%</div>
        </v-card>
      </v-col>
    </v-row>

    <!-- PERTUMBUHAN & PENAJAMAN USAHA -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div class="mb-2 mb-md-0">
          <div class="subtitle-1 font-weight-bold">Pertumbuhan &amp; Penajaman Usaha</div>
          <div class="caption grey--text">
            Evaluasi kualitas ekspansi, efisiensi HPP, perputaran modal stok, dan fokus strategi untuk memperbesar skala bisnis ({{ period }})
          </div>
        </div>
        <v-chip
          small
          :color="businessGrowthInsight.chipColor"
          :class="businessGrowthInsight.chipText"
          class="font-weight-bold"
        >
          {{ businessGrowthInsight.statusLabel }}
        </v-chip>
      </div>

      <v-row class="mb-3">
        <v-col cols="12" sm="6" md="3" class="mb-2 mb-md-0">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f7faf8'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">EFISIENSI HPP / OMZET</div>
            <div class="subtitle-1 font-weight-bold mt-1 tabular-num">
              {{ hppRatioPercent }}%
            </div>
            <div class="caption grey--text mt-1">
              {{ hppRatioPercent <= 65 ? 'Beban pokok terkendali (≤ 65%)' : 'HPP tinggi, evaluasi harga/bahan' }}
            </div>
          </v-sheet>
        </v-col>

        <v-col cols="12" sm="6" md="3" class="mb-2 mb-md-0">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f7faf8'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">PERBANDINGAN AOV HARI INI</div>
            <div
              class="subtitle-1 font-weight-bold mt-1 tabular-num"
              :class="aovDiffPercent >= 0 ? 'teal--text text--lighten-2' : 'orange--text text--lighten-2'"
            >
              {{ aovDiffPercent >= 0 ? '+' : '' }}{{ aovDiffPercent }}%
            </div>
            <div class="caption grey--text mt-1">
              Hari ini Rp {{ todayData.avg_basket.toLocaleString('id-ID') }} vs rata-rata
            </div>
          </v-sheet>
        </v-col>

        <v-col cols="12" sm="6" md="3" class="mb-2 mb-md-0">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f7faf8'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">RASIO STOK VS PENJUALAN</div>
            <div class="subtitle-1 font-weight-bold mt-1 tabular-num">
              {{ stockToSalesRatio }}x
            </div>
            <div class="caption grey--text mt-1">
              {{ stockToSalesRatio <= 1.2 ? 'Modal stok berputar gesit' : 'Modal tertahan cukup besar di stok' }}
            </div>
          </v-sheet>
        </v-col>

        <v-col cols="12" sm="6" md="3">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f7faf8'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">KESIAPAN OPERASIONAL</div>
            <div class="subtitle-1 font-weight-bold mt-1 tabular-num">
              {{ totalLowStockCount }} stok kritis
            </div>
            <div class="caption grey--text mt-1">
              Jam puncak: {{ peakHourLabel }}
            </div>
          </v-sheet>
        </v-col>
      </v-row>

      <v-sheet :color="$vuetify.theme.dark ? '#242927' : '#f1f7f4'" class="pa-3 pa-md-4 rounded-xl">
        <v-row>
          <v-col cols="12" md="7" class="py-1">
            <div class="body-2 font-weight-bold mb-1">Diagnosis Pertumbuhan Saat Ini</div>
            <div class="body-2 grey--text text--darken-2">
              {{ businessGrowthInsight.diagnosisText }}
            </div>
          </v-col>
          <v-col cols="12" md="5" class="py-1">
            <div class="body-2 font-weight-bold mb-1">Langkah Penajaman Usaha</div>
            <div class="body-2 grey--text text--darken-2">
              {{ businessGrowthInsight.sharpeningAction }}
            </div>
          </v-col>
        </v-row>
      </v-sheet>
    </v-card>

        <!-- ANALISIS AI GRATIS BERBASIS DATA -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div class="mb-2 mb-md-0">
          <div class="d-flex flex-wrap align-center">
            <v-icon small color="#0f4c3a" class="mr-2">mdi-robot-outline</v-icon>
            <span class="subtitle-1 font-weight-bold">Analisis AI Gratis Berbasis Data</span>
            <v-chip
              v-if="aiAnalysis"
              x-small
              class="ml-2 font-weight-bold"
              :color="aiHealthChipColor"
              :class="aiHealthChipText"
            >
              {{ aiAnalysis.tingkat_kesehatan }} · Skor {{ aiAnalysis.skor_pertumbuhan }}/100
            </v-chip>
          </div>
          <div class="caption grey--text mt-1">
            Mengevaluasi KPI, tren kuartalan, HPP, stok, dan jam sibuk ({{ period }}, tahun {{ selectedYear }})
          </div>
        </div>

        <div class="d-flex align-center">
          <v-btn
            small
            depressed
            color="#0f4c3a"
            dark
            class="rounded-lg font-weight-bold mr-2"
            :loading="isAiLoading"
            @click="runAiAnalysis(false)"
          >
            <v-icon left small>mdi-auto-fix</v-icon>
            {{ aiAnalysis ? 'Analisis Ulang' : 'Jalankan Analisis AI' }}
          </v-btn>
          <v-btn
            v-if="aiAnalysis"
            icon
            small
            outlined
            class="rounded-lg"
            :loading="isAiLoading"
            title="Paksa perbarui hasil dari AI"
            @click="runAiAnalysis(true)"
          >
            <v-icon small>mdi-cached</v-icon>
          </v-btn>
        </div>
      </div>

      <transition name="slide-fade">
        <v-alert v-if="aiAnalysis && aiAnalysis.notice" type="info" dense outlined class="rounded-lg mb-3">
          {{ aiAnalysis.notice }}
        </v-alert>
      </transition>

      <transition name="slide-fade">
        <v-alert v-if="aiError" type="error" dense outlined class="rounded-lg mb-3">
          {{ aiError }}
        </v-alert>
      </transition>

      <div
        v-if="!aiAnalysis && !isAiLoading"
        class="pa-4 rounded-xl text-center"
        :style="{ backgroundColor: $vuetify.theme.dark ? '#282828' : '#f7faf8' }"
      >
        <div class="body-2 font-weight-medium mb-1">
          Analisis penajaman usaha siap dijalankan
        </div>
        <div class="caption grey--text">
          Klik <strong>Jalankan Analisis AI</strong> untuk mendapatkan diagnosis kekuatan, potensi kebocoran margin/stok, dan rekomendasi prioritas.
        </div>
      </div>

      <div v-else-if="aiAnalysis">
        <v-sheet :color="$vuetify.theme.dark ? '#242927' : '#f1f7f4'" class="pa-3 pa-md-4 rounded-xl mb-4">
          <div class="caption font-weight-bold grey--text mb-1">RINGKASAN EKSEKUTIF</div>
          <div class="body-2 mb-2">{{ aiAnalysis.ringkasan_eksekutif }}</div>
          <div class="caption teal--text text--lighten-2 font-weight-bold">
            Fokus Bulan Depan: {{ aiAnalysis.fokus_bulan_depan }}
          </div>
        </v-sheet>

        <v-row class="mb-3">
          <v-col cols="12" md="6" class="py-1">
            <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#fafafa'" class="pa-3 rounded-xl h-100">
              <div class="caption font-weight-bold teal--text text--lighten-2 mb-2">KEKUATAN TERBUKTI DI DATA</div>
              <div
                v-for="(str, i) in aiAnalysis.kekuatan_utama"
                :key="'str-' + i"
                class="body-2 mb-1"
              >
                &bull; {{ str }}
              </div>
            </v-sheet>
          </v-col>
          <v-col cols="12" md="6" class="py-1">
            <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#fafafa'" class="pa-3 rounded-xl h-100">
              <div class="caption font-weight-bold orange--text text--darken-2 mb-2">RISIKO &amp; POTENSI KEBOCORAN</div>
              <div
                v-for="(rsk, i) in aiAnalysis.risiko_kebocoran"
                :key="'rsk-' + i"
                class="body-2 mb-1"
              >
                &bull; {{ rsk }}
              </div>
            </v-sheet>
          </v-col>
        </v-row>

        <div class="caption font-weight-bold grey--text mb-2">REKOMENDASI TERBAIK BERDASARKAN DATA</div>
        <v-row>
          <v-col
            v-for="(rec, idx) in aiAnalysis.rekomendasi_utama"
            :key="'rec-' + idx"
            cols="12"
            md="6"
            class="mb-2"
          >
            <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f7faf8'" class="pa-3 pa-md-4 rounded-xl h-100 stat-tile-light">
              <div class="d-flex justify-space-between align-start mb-2">
                <div class="subtitle-2 font-weight-bold pr-2">
                  {{ idx + 1 }}. {{ rec.judul }}
                </div>
                <v-chip
                  x-small
                  class="font-weight-bold"
                  :color="rec.prioritas === 'Tinggi' ? 'red lighten-5' : 'amber lighten-5'"
                  :class="rec.prioritas === 'Tinggi' ? 'red--text' : 'orange--text text--darken-4'"
                >
                  {{ rec.fokus_area }} · {{ rec.prioritas }}
                </v-chip>
              </div>
              <div class="caption grey--text mb-1">
                <strong>Bukti Data:</strong> {{ rec.bukti_data }}
              </div>
              <div class="body-2 mb-2">
                <strong>Aksi:</strong> {{ rec.langkah_aksi }}
              </div>
              <div class="caption teal--text text--lighten-2 font-weight-medium">
                Target Dampak: {{ rec.target_dampak }}
              </div>
            </v-sheet>
          </v-col>
        </v-row>

        <div class="caption grey--text mt-2 d-flex flex-wrap justify-space-between">
          <span>
            {{ aiAnalysis.mode_label }} · {{ aiAnalysis.model }} {{ aiAnalysis.from_cache ? '(Cache)' : '' }}
          </span>
          <span v-if="aiAnalysis.generated_at">{{ aiAnalysis.generated_at }}</span>
        </div>
      </div>
    </v-card>


    <!-- GRAFIK TREN BULANAN 12 BULAN DALAM 1 TAHUN -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div class="mb-2 mb-md-0">
          <div class="subtitle-1 font-weight-bold">Grafik Tren Bulanan Tahun {{ selectedYear }}</div>
          <div class="caption grey--text">
            Keuntungan penjualan (Net Profit = Harga Jual Bersih &minus; Tax &minus; HPP Produk/Bahan Baku) per bulan
          </div>
        </div>
        <div class="d-flex flex-wrap align-center">
          <v-btn-toggle v-model="monthlyMetric" mandatory dense color="#0f4c3a" class="rounded-lg mr-2 mb-1 mb-sm-0">
            <v-btn small value="net_profit">Net Profit</v-btn>
            <v-btn small value="net_sales">Penjualan Bersih</v-btn>
            <v-btn small value="total_cost">HPP</v-btn>
          </v-btn-toggle>
          <v-select
            v-model="selectedYear"
            :items="yearOptions"
            outlined
            dense
            hide-details
            class="rounded-lg"
            style="width: 100px;"
            @change="loadAnalyticsData"
          ></v-select>
        </div>
      </div>

      <!-- Ringkasan Tahunan -->
      <v-row class="mb-3">
        <v-col cols="12" sm="4" class="py-1">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f4f8f6'" class="pa-3 rounded-xl">
            <div class="caption grey--text">TOTAL NET PROFIT ({{ selectedYear }})</div>
            <div class="subtitle-1 font-weight-bold teal--text text--lighten-2 tabular-num">
              Rp {{ annualTotals.net_profit.toLocaleString('id-ID') }}
            </div>
          </v-sheet>
        </v-col>
        <v-col cols="12" sm="4" class="py-1">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#fafafa'" class="pa-3 rounded-xl">
            <div class="caption grey--text">TOTAL PENJUALAN BERSIH ({{ selectedYear }})</div>
            <div class="subtitle-1 font-weight-bold tabular-num">
              Rp {{ annualTotals.net_sales.toLocaleString('id-ID') }}
            </div>
          </v-sheet>
        </v-col>
        <v-col cols="12" sm="4" class="py-1">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#fafafa'" class="pa-3 rounded-xl">
            <div class="caption grey--text">BULAN TERTINGGI ({{ bestMonth.label }})</div>
            <div class="subtitle-1 font-weight-bold orange--text text--darken-2 tabular-num">
              Rp {{ Number(bestMonth[monthlyMetric] || 0).toLocaleString('id-ID') }}
            </div>
          </v-sheet>
        </v-col>
      </v-row>

      <!-- Batang 12 Bulan Responsif dengan Tooltip -->
      <div style="overflow-x: auto; white-space: nowrap;">
        <div class="d-flex align-end justify-space-between pt-5 px-2" style="height: 185px; min-width: 620px;">
          <div
            v-for="(m, idx) in formattedMonthlyTrend"
            :key="m.month"
            class="d-flex flex-column align-center mx-1"
            style="min-width: 42px; flex: 1;"
          >
            <div class="caption font-weight-bold mb-1 tabular-num" style="font-size: 10px;">
              {{ m.value !== 0 ? formatCompactRp(m.value) : '' }}
            </div>
            <v-tooltip top>
              <template v-slot:activator="{ on, attrs }">
                <div
                  v-bind="attrs"
                  v-on="on"
                  class="rounded-t-lg peak-bar"
                  :style="{
                    width: '100%',
                    maxWidth: '34px',
                    height: (barsAnimated ? Math.max(8, m.heightPercent) : 8) + 'px',
                    backgroundColor: m.value < 0 ? '#e53935' : m.barColor,
                    opacity: m.value === 0 ? 0.22 : 1,
                    transitionDelay: (idx * 30) + 'ms'
                  }"
                ></div>
              </template>
              <div>
                <div class="font-weight-bold">{{ m.label }} {{ selectedYear }} ({{ m.transactions }} order)</div>
                <div>Penjualan Bersih (non-tax): Rp {{ m.net_sales.toLocaleString('id-ID') }}</div>
                <div>HPP Produk/Bahan: Rp {{ m.total_cost.toLocaleString('id-ID') }}</div>
                <div class="font-weight-bold">Net Profit: Rp {{ m.net_profit.toLocaleString('id-ID') }}</div>
              </div>
            </v-tooltip>
            <div class="caption font-weight-medium mt-1" style="font-size: 11px;">
              {{ m.label }}
            </div>
          </div>
        </div>
      </div>
    </v-card>

    <!-- GRAFIK & ANALISIS TREN PER KUARTAL (3 BULANAN) -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div class="mb-2 mb-md-0">
          <div class="subtitle-1 font-weight-bold">Grafik Tren Per Kuartal ({{ selectedYear }})</div>
          <div class="caption grey--text">
            Pendapatan bersih setelah HPP (Net Profit = Penjualan Bersih &minus; HPP) per blok 3 bulan untuk proyeksi bulan ke depan
          </div>
        </div>
        <v-chip
          small
          :color="$vuetify.theme.dark ? 'teal darken-4' : 'teal lighten-5'"
          :class="$vuetify.theme.dark ? 'teal--text text--lighten-3' : 'teal--text'"
          class="font-weight-bold"
        >
          {{ quarterForecast.trendLabel }}
        </v-chip>
      </div>

      <!-- Grafik Batang Full Lebar Q1 - Q4 -->
      <div class="mb-4">
        <div class="d-flex flex-wrap justify-space-between align-center mb-2">
          <div class="caption font-weight-bold grey--text">
            PERBANDINGAN PENJUALAN BERSIH, HPP &amp; NET PROFIT ({{ selectedYear }})
          </div>
          <div class="d-flex flex-wrap align-center">
            <span class="d-inline-flex align-center caption mr-3">
              <span class="rounded-circle mr-1" style="width: 9px; height: 9px; background: #0f4c3a; display: inline-block;"></span>
              Bersih
            </span>
            <span class="d-inline-flex align-center caption mr-3">
              <span class="rounded-circle mr-1" style="width: 9px; height: 9px; background: #e53935; display: inline-block;"></span>
              HPP
            </span>
            <span class="d-inline-flex align-center caption">
              <span class="rounded-circle mr-1" style="width: 9px; height: 9px; background: #f5820d; display: inline-block;"></span>
              Net Profit
            </span>
          </div>
        </div>

        <svg
          viewBox="0 0 800 220"
          style="width: 100%; height: 220px; display: block;"
        >
          <line
            v-for="y in [28, 88, 148]"
            :key="y"
            x1="24"
            :y1="y"
            x2="776"
            :y2="y"
            :stroke="$vuetify.theme.dark ? 'rgba(255,255,255,0.08)' : 'rgba(0,0,0,0.08)'"
            stroke-dasharray="4 4"
            stroke-width="1"
          />
          <line
            x1="24"
            y1="172"
            x2="776"
            y2="172"
            :stroke="$vuetify.theme.dark ? 'rgba(255,255,255,0.16)' : 'rgba(0,0,0,0.14)'"
            stroke-width="1"
          />

          <g
            v-for="(bar, idx) in quarterlyChartBars"
            :key="bar.quarter"
          >
            <rect
              :x="bar.xSales"
              :y="172 - (barsAnimated ? bar.hSales : 2)"
              :width="bar.barWidth"
              :height="barsAnimated ? bar.hSales : 2"
              rx="4"
              fill="#0f4c3a"
              class="peak-bar"
              :style="{ transitionDelay: (idx * 45) + 'ms' }"
            >
              <title>{{ bar.quarter }} ({{ bar.monthsLabel }}) - Penjualan Bersih: Rp {{ bar.net_sales.toLocaleString('id-ID') }}</title>
            </rect>

            <rect
              :x="bar.xCost"
              :y="172 - (barsAnimated ? bar.hCost : 2)"
              :width="bar.barWidth"
              :height="barsAnimated ? bar.hCost : 2"
              rx="4"
              fill="#e53935"
              class="peak-bar"
              :style="{ transitionDelay: (idx * 45 + 20) + 'ms' }"
            >
              <title>{{ bar.quarter }} ({{ bar.monthsLabel }}) - HPP: Rp {{ bar.total_cost.toLocaleString('id-ID') }}</title>
            </rect>

            <rect
              :x="bar.xProfit"
              :y="172 - (barsAnimated ? bar.hProfit : 2)"
              :width="bar.barWidth"
              :height="barsAnimated ? bar.hProfit : 2"
              rx="4"
              :fill="bar.net_profit < 0 ? '#b71c1c' : '#f5820d'"
              class="peak-bar"
              :style="{ transitionDelay: (idx * 45 + 40) + 'ms' }"
            >
              <title>{{ bar.quarter }} ({{ bar.monthsLabel }}) - Net Profit: Rp {{ bar.net_profit.toLocaleString('id-ID') }}</title>
            </rect>

            <text
              :x="bar.xProfit + bar.barWidth / 2"
              :y="165 - (barsAnimated ? bar.hProfit : 2)"
              text-anchor="middle"
              font-size="10"
              font-weight="700"
              :fill="$vuetify.theme.dark ? '#ffcc80' : '#d86b00'"
            >
              {{ formatCompactRp(bar.net_profit) }}
            </text>

            <text
              :x="bar.centerX"
              y="190"
              text-anchor="middle"
              font-size="12"
              font-weight="700"
              :fill="$vuetify.theme.dark ? '#e0e0e0' : '#333333'"
            >
              {{ bar.quarter }}
            </text>
            <text
              :x="bar.centerX"
              y="206"
              text-anchor="middle"
              font-size="10"
              :fill="$vuetify.theme.dark ? '#9e9e9e' : '#757575'"
            >
              {{ bar.monthsLabel }}
            </text>
          </g>
        </svg>
      </div>

      <!-- Ringkasan 4 Kuartal (Q1 - Q4) -->
      <v-row class="mb-3">
        <v-col
          v-for="q in quarterlySummary"
          :key="q.quarter"
          cols="12"
          sm="6"
          md="3"
          class="mb-2 mb-md-0"
        >
          <v-sheet
            :color="$vuetify.theme.dark ? '#282828' : '#f7faf8'"
            class="pa-3 rounded-xl h-100"
          >
            <div class="d-flex justify-space-between align-center">
              <span class="caption font-weight-bold grey--text">{{ q.quarter }} ({{ q.monthsLabel }})</span>
              <v-chip
                v-if="q.qoqPercent !== null"
                x-small
                :color="q.qoqPercent >= 0 ? 'green lighten-5' : 'red lighten-5'"
                :class="q.qoqPercent >= 0 ? 'green--text' : 'red--text'"
                class="font-weight-bold"
              >
                {{ q.qoqPercent >= 0 ? '+' : '' }}{{ q.qoqPercent }}%
              </v-chip>
            </div>
            <div
              class="subtitle-1 font-weight-bold mt-1 tabular-num"
              :class="q.net_profit >= 0 ? 'teal--text text--lighten-2' : 'red--text'"
            >
              Rp {{ q.net_profit.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text tabular-num">
              Bersih: Rp {{ q.net_sales.toLocaleString('id-ID') }} · HPP: Rp {{ q.total_cost.toLocaleString('id-ID') }}
            </div>
          </v-sheet>
        </v-col>
      </v-row>

      <!-- Analisis Bulan ke Depan dari Tren 3 Bulanan -->
      <v-sheet
        :color="$vuetify.theme.dark ? '#242927' : '#f1f7f4'"
        class="pa-3 pa-md-4 rounded-xl"
      >
        <v-row align="center">
          <v-col cols="12" md="4">
            <div class="caption grey--text font-weight-bold">ESTIMASI NET PROFIT / BULAN DEPAN</div>
            <div class="headline font-weight-bold teal--text text--lighten-2 mt-1 tabular-num">
              Rp {{ quarterForecast.estimatedNextMonthProfit.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">
              Basis {{ quarterForecast.referenceQuarter }} (rata-rata Rp {{ quarterForecast.avgMonthlyProfit.toLocaleString('id-ID') }}/bln)
            </div>
          </v-col>
          <v-col cols="12" md="8">
            <div class="body-2 grey--text text--darken-2">
              {{ quarterForecast.analysisText }}
            </div>
          </v-col>
        </v-row>
      </v-sheet>
    </v-card>

        <!-- ANALITIK NET PROFIT TAHUN KE TAHUN (YoY) -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div class="mb-2 mb-md-0">
          <div class="subtitle-1 font-weight-bold">Analitik Net Profit Tahun ke Tahun</div>
          <div class="caption grey--text">
            Perbandingan laba bersih (Net Profit = Penjualan Bersih &minus; Tax &minus; HPP), omzet, dan pertumbuhan YoY antar tahun
          </div>
        </div>
        <v-chip
          small
          :color="yearlyGrowthChip.color"
          :class="yearlyGrowthChip.textClass"
          class="font-weight-bold"
        >
          {{ yearlyGrowthChip.label }}
        </v-chip>
      </div>

      <!-- Ringkasan Kumulatif Semua Tahun -->
      <v-row class="mb-3">
        <v-col cols="12" sm="4" class="py-1">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#f4f8f6'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">TOTAL NET PROFIT (SEMUA TAHUN)</div>
            <div class="subtitle-1 font-weight-bold teal--text text--lighten-2 mt-1 tabular-num">
              Rp {{ yearlySummaryStats.totalProfit.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">Akumulasi {{ yearlyProfitTrend.length }} tahun tercatat</div>
          </v-sheet>
        </v-col>
        <v-col cols="12" sm="4" class="py-1">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#fafafa'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">TAHUN TERBAIK</div>
            <div class="subtitle-1 font-weight-bold orange--text text--darken-2 mt-1 tabular-num">
              {{ yearlySummaryStats.bestYear.year }} · Rp {{ yearlySummaryStats.bestYear.net_profit.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">Margin {{ yearlySummaryStats.bestYear.margin }}%</div>
          </v-sheet>
        </v-col>
        <v-col cols="12" sm="4" class="py-1">
          <v-sheet :color="$vuetify.theme.dark ? '#282828' : '#fafafa'" class="pa-3 rounded-xl h-100 stat-tile-light">
            <div class="caption grey--text font-weight-bold">RATA-RATA NET PROFIT / TAHUN</div>
            <div class="subtitle-1 font-weight-bold mt-1 tabular-num">
              Rp {{ yearlySummaryStats.avgProfit.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">Rata-rata margin {{ yearlySummaryStats.avgMargin }}%</div>
          </v-sheet>
        </v-col>
      </v-row>

      <!-- Grafik Batang Net Profit Antar Tahun -->
      <div style="overflow-x: auto; white-space: nowrap;" class="mb-3">
        <div
          class="d-flex align-end justify-space-around pt-6 px-4"
          style="height: 185px; min-width: 360px;"
        >
          <div
            v-for="(yr, idx) in formattedYearlyTrend"
            :key="'yr-bar-' + yr.year"
            class="d-flex flex-column align-center mx-2"
            style="min-width: 56px; flex: 1; max-width: 90px;"
          >
            <div class="caption font-weight-bold mb-1 tabular-num" style="font-size: 11px;">
              {{ yr.net_profit !== 0 ? formatCompactRp(yr.net_profit) : 'Rp 0' }}
            </div>
            <v-tooltip top>
              <template v-slot:activator="{ on, attrs }">
                <div
                  v-bind="attrs"
                  v-on="on"
                  class="rounded-t-lg peak-bar"
                  :style="{
                    width: '100%',
                    maxWidth: '48px',
                    height: (barsAnimated ? Math.max(10, yr.heightPercent) : 8) + 'px',
                    backgroundColor: yr.net_profit < 0
                      ? '#e53935'
                      : (yr.year === Number(selectedYear) ? '#f5820d' : '#0f4c3a'),
                    opacity: yr.net_profit === 0 ? 0.25 : 1,
                    transitionDelay: (idx * 50) + 'ms'
                  }"
                ></div>
              </template>
              <div>
                <div class="font-weight-bold">Tahun {{ yr.year }} ({{ yr.transactions }} order)</div>
                <div>Penjualan Bersih: Rp {{ yr.net_sales.toLocaleString('id-ID') }}</div>
                <div>HPP: Rp {{ yr.total_cost.toLocaleString('id-ID') }}</div>
                <div class="font-weight-bold">Net Profit: Rp {{ yr.net_profit.toLocaleString('id-ID') }} ({{ yr.margin }}%)</div>
                <div v-if="yr.yoyPercent !== null">
                  Pertumbuhan YoY: {{ yr.yoyPercent >= 0 ? '+' : '' }}{{ yr.yoyPercent }}%
                </div>
              </div>
            </v-tooltip>
            <div
              class="caption mt-1"
              :class="yr.year === Number(selectedYear) ? 'font-weight-bold orange--text text--darken-2' : 'font-weight-medium'"
              style="font-size: 12px;"
            >
              {{ yr.year }}
            </div>
          </div>
        </div>
      </div>

      <!-- Tabel Rincian Tahun ke Tahun -->
      <v-simple-table dense class="rounded-lg" :style="{ backgroundColor: $vuetify.theme.dark ? '#252525' : '#fafafa' }">
        <template v-slot:default>
          <thead>
            <tr>
              <th class="text-left">Tahun</th>
              <th class="text-right">Order</th>
              <th class="text-right">Penjualan Bersih</th>
              <th class="text-right">HPP</th>
              <th class="text-right">Net Profit</th>
              <th class="text-right">Margin</th>
              <th class="text-right">YoY</th>
            </tr>
          </thead>
          <tbody>
            <tr
              v-for="yr in formattedYearlyTrend"
              :key="'yr-row-' + yr.year"
              :style="yr.year === Number(selectedYear) ? { backgroundColor: $vuetify.theme.dark ? 'rgba(245,130,13,0.12)' : 'rgba(15,76,58,0.06)' } : {}"
            >
              <td class="font-weight-bold">
                {{ yr.year }}
                <v-chip
                  v-if="yr.year === Number(selectedYear)"
                  x-small
                  color="#0f4c3a"
                  dark
                  class="ml-1"
                >
                  Aktif
                </v-chip>
              </td>
              <td class="text-right tabular-num">{{ yr.transactions.toLocaleString('id-ID') }}</td>
              <td class="text-right tabular-num">Rp {{ yr.net_sales.toLocaleString('id-ID') }}</td>
              <td class="text-right tabular-num">Rp {{ yr.total_cost.toLocaleString('id-ID') }}</td>
              <td
                class="text-right font-weight-bold tabular-num"
                :class="yr.net_profit >= 0 ? 'teal--text text--lighten-2' : 'red--text'"
              >
                Rp {{ yr.net_profit.toLocaleString('id-ID') }}
              </td>
              <td class="text-right tabular-num">{{ yr.margin }}%</td>
              <td class="text-right">
                <v-chip
                  v-if="yr.yoyPercent !== null"
                  x-small
                  :color="$vuetify.theme.dark ? (yr.yoyPercent >= 0 ? 'green darken-4' : 'red darken-4') : (yr.yoyPercent >= 0 ? 'green lighten-5' : 'red lighten-5')"
                  :class="$vuetify.theme.dark ? (yr.yoyPercent >= 0 ? 'green--text text--lighten-3' : 'red--text text--lighten-3') : (yr.yoyPercent >= 0 ? 'green--text' : 'red--text')"
                  class="font-weight-bold"
                >
                  {{ yr.yoyPercent >= 0 ? '+' : '' }}{{ yr.yoyPercent }}%
                </v-chip>
                <span v-else class="caption grey--text">-</span>
              </td>
            </tr>
          </tbody>
        </template>
      </v-simple-table>
    </v-card>


    <!-- VALUASI STOK SAAT INI (BERBASIS HPP) -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div>
          <div class="subtitle-1 font-weight-bold">Valuasi Stok Saat Ini (Berbasis HPP)</div>
          <div class="caption grey--text">Nilai aset stok aktif saat ini dihitung dari stok &times; HPP (non-resep)</div>
        </div>
        <v-chip
          small
          :color="$vuetify.theme.dark ? 'teal darken-4' : 'teal lighten-5'"
          :class="$vuetify.theme.dark ? 'teal--text text--lighten-3' : 'teal--text'"
          class="font-weight-bold"
        >
          Total: Rp {{ animatedTotalValuation.toLocaleString('id-ID') }}
        </v-chip>
      </div>

      <v-row>
        <v-col cols="12" md="4">
          <v-sheet
            :color="$vuetify.theme.dark ? '#282828' : '#f4f8f6'"
            class="pa-4 rounded-xl h-100 stat-tile-light"
          >
            <div class="caption grey--text font-weight-bold">TOTAL VALUASI STOK</div>
            <div class="headline font-weight-bold teal--text text--lighten-2 mt-1 tabular-num">
              Rp {{ animatedTotalValuation.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">Gabungan bahan baku &amp; produk non-resep</div>
          </v-sheet>
        </v-col>

        <v-col cols="12" sm="6" md="4">
          <v-sheet
            :color="$vuetify.theme.dark ? '#282828' : '#fafafa'"
            class="pa-4 rounded-xl h-100 stat-tile-light"
          >
            <div class="caption grey--text font-weight-bold">VALUASI BAHAN BAKU</div>
            <div class="title font-weight-bold mt-1 tabular-num">
              Rp {{ inventoryValuation.raw_material_valuation.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">{{ inventoryValuation.raw_material_count }} item bahan baku</div>
          </v-sheet>
        </v-col>

        <v-col cols="12" sm="6" md="4">
          <v-sheet
            :color="$vuetify.theme.dark ? '#282828' : '#fafafa'"
            class="pa-4 rounded-xl h-100 stat-tile-light"
          >
            <div class="caption grey--text font-weight-bold">VALUASI PRODUK NON-RESEP</div>
            <div class="title font-weight-bold mt-1 tabular-num">
              Rp {{ inventoryValuation.non_recipe_product_valuation.toLocaleString('id-ID') }}
            </div>
            <div class="caption grey--text mt-1">{{ inventoryValuation.non_recipe_product_count }} produk non-resep</div>
          </v-sheet>
        </v-col>
      </v-row>
    </v-card>

    <!-- GRAFIK TREN HARIAN (OMZET VS LABA) -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-3">
        <div class="mb-2 mb-md-0">
          <div class="subtitle-1 font-weight-bold">Grafik Tren Penjualan &amp; Net Profit Harian</div>
          <div class="caption grey--text">
            Arahkan kursor atau sentuh grafik untuk melihat detail {{ chartMetric === 'total' ? 'omzet' : 'net profit' }} harian ({{ period }})
          </div>
        </div>
        <div class="d-flex align-center">
          <v-btn-toggle v-model="chartMetric" mandatory dense color="#0f4c3a" class="rounded-lg">
            <v-btn small value="total">Omzet</v-btn>
            <v-btn small value="profit">Net Profit</v-btn>
          </v-btn-toggle>
        </div>
      </div>

      <div v-if="dailyTrend.length === 0" class="text-center py-8 grey--text body-2">
        Belum ada data grafik pada periode ini.
      </div>

      <div v-else>
        <div
          class="d-flex flex-wrap justify-space-between align-center mb-3 pa-3 rounded-xl"
          :style="{ backgroundColor: $vuetify.theme.dark ? '#2d2d2d' : '#f5f5f5' }"
        >
          <div class="d-flex flex-wrap">
            <div class="mr-6 mb-2 mb-md-0">
              <div class="caption grey--text">
                Puncak {{ chartMetric === 'total' ? 'Omzet' : 'Net Profit' }} ({{ peakDay.label }})
              </div>
              <div class="subtitle-2 font-weight-bold teal--text text--lighten-2 tabular-num">
                Rp {{ Number(peakDay[chartMetric] || 0).toLocaleString('id-ID') }}
              </div>
            </div>
            <div>
              <div class="caption grey--text">
                Rata-rata {{ chartMetric === 'total' ? 'Omzet' : 'Net Profit' }} / Hari
              </div>
              <div class="subtitle-2 font-weight-bold tabular-num">
                Rp {{ dailyAverage.toLocaleString('id-ID') }}
              </div>
            </div>
          </div>

          <transition name="fade-fast">
            <div v-if="activeDailyPoint" class="mt-2 mt-sm-0 text-sm-right">
              <div
                class="caption font-weight-bold"
                :class="chartMetric === 'total' ? 'teal--text text--lighten-2' : 'orange--text text--lighten-2'"
              >
                {{ activeDailyPoint.label }}
              </div>
              <div class="subtitle-2 font-weight-bold tabular-num">
                Rp {{ Number(activeDailyPoint[chartMetric] || 0).toLocaleString('id-ID') }}
              </div>
            </div>
          </transition>
        </div>

        <div
          ref="dailyChartWrap"
          class="daily-chart-container"
          @mousemove="onDailyChartPointer"
          @touchstart.passive="onDailyChartPointer"
          @touchmove.passive="onDailyChartPointer"
          @mouseleave="hoveredDayIndex = null"
          @touchend="hoveredDayIndex = null"
        >
          <svg
            :key="chartKey"
            viewBox="0 0 800 180"
            preserveAspectRatio="none"
            class="daily-chart-svg"
          >
            <defs>
              <linearGradient :id="'dailyGrad-' + chartMetric" x1="0" y1="0" x2="0" y2="1">
                <stop
                  offset="0%"
                  :stop-color="chartMetric === 'total' ? '#0f4c3a' : '#f5820d'"
                  stop-opacity="0.30"
                />
                <stop
                  offset="100%"
                  :stop-color="chartMetric === 'total' ? '#43a047' : '#ffb74d'"
                  stop-opacity="0.02"
                />
              </linearGradient>
            </defs>

            <line
              v-for="g in [26, 88, 150]"
              :key="g"
              x1="12"
              :y1="g"
              x2="788"
              :y2="g"
              :stroke="$vuetify.theme.dark ? 'rgba(255,255,255,0.08)' : 'rgba(0,0,0,0.07)'"
              stroke-dasharray="4 4"
              stroke-width="1"
            />

            <path
              v-if="dailyChartAreaPath"
              :d="dailyChartAreaPath"
              :fill="'url(#dailyGrad-' + chartMetric + ')'"
            />

            <path
              v-if="dailyChartLinePath"
              :d="dailyChartLinePath"
              fill="none"
              :stroke="chartMetric === 'total' ? '#0f4c3a' : '#f5820d'"
              stroke-width="3.5"
              stroke-linecap="round"
              stroke-linejoin="round"
            />

            <g v-if="dailyChartPoints.length > 0 && dailyChartPoints.length <= 35">
              <circle
                v-for="(pt, idx) in dailyChartPoints"
                :key="idx"
                :cx="pt.x"
                :cy="pt.y"
                :r="hoveredDayIndex === idx ? 6 : 3"
                :fill="chartMetric === 'total' ? '#0f4c3a' : '#f5820d'"
              />
            </g>

            <g v-if="activeDailyCoords">
              <line
                :x1="activeDailyCoords.x"
                y1="14"
                :x2="activeDailyCoords.x"
                y2="156"
                :stroke="chartMetric === 'total' ? '#0f4c3a' : '#f5820d'"
                stroke-width="1.5"
                stroke-dasharray="3 3"
              />
              <circle
                :cx="activeDailyCoords.x"
                :cy="activeDailyCoords.y"
                r="10"
                :fill="chartMetric === 'total' ? '#0f4c3a' : '#f5820d'"
                fill-opacity="0.22"
                class="pulse-ring"
              />
              <circle
                :cx="activeDailyCoords.x"
                :cy="activeDailyCoords.y"
                r="6"
                :fill="$vuetify.theme.dark ? '#1e1e1e' : '#ffffff'"
                :stroke="chartMetric === 'total' ? '#0f4c3a' : '#f5820d'"
                stroke-width="3"
              />
            </g>
          </svg>

          <transition name="tooltip-pop">
            <div
              v-if="activeDailyPoint && activeDailyCoords"
              class="daily-chart-tooltip elevation-4"
              :class="$vuetify.theme.dark ? 'grey darken-4 white--text' : 'white grey--text text--darken-4'"
              :style="dailyTooltipStyle"
            >
              <div class="caption font-weight-bold mb-1">
                {{ activeDailyPoint.label }}
                <span v-if="activeDailyPoint.transactions !== undefined" class="grey--text font-weight-regular">
                  ({{ activeDailyPoint.transactions }} order)
                </span>
              </div>
              <div class="caption d-flex justify-space-between tabular-num">
                <span class="grey--text mr-3">Omzet:</span>
                <span class="font-weight-bold">Rp {{ Number(activeDailyPoint.total || 0).toLocaleString('id-ID') }}</span>
              </div>
              <div class="caption d-flex justify-space-between tabular-num">
                <span class="grey--text mr-3">Net Profit:</span>
                <span
                  class="font-weight-bold"
                  :class="Number(activeDailyPoint.profit || 0) >= 0 ? 'teal--text text--lighten-1' : 'red--text'"
                >
                  Rp {{ Number(activeDailyPoint.profit || 0).toLocaleString('id-ID') }}
                </span>
              </div>
            </div>
          </transition>
        </div>

        <div class="d-flex justify-space-between caption grey--text px-2 mt-1">
          <span>{{ dailyTrend[0] ? dailyTrend[0].label : '' }}</span>
          <span v-if="dailyTrend.length > 2">{{ dailyTrend[Math.floor(dailyTrend.length / 2)].label }}</span>
          <span>{{ dailyTrend[dailyTrend.length - 1] ? dailyTrend[dailyTrend.length - 1].label : '' }}</span>
        </div>
      </div>
    </v-card>

    <!-- GRAFIK BATANG JAM SIBUK (PEAK HOURS) -->
    <v-card flat outlined class="pa-4 pa-md-5 rounded-xl mb-4 kpi-card anim-fade-up" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="subtitle-1 font-weight-bold">Distribusi Jam Sibuk (Peak Hours)</div>
      <div class="caption grey--text mb-4">Waktu transaksi paling padat untuk optimasi jadwal operasional</div>

      <div v-if="peakHours.length === 0" class="text-center py-6 grey--text body-2">
        Belum ada data jam transaksi.
      </div>

      <div v-else style="overflow-x: auto; white-space: nowrap;">
        <div class="d-flex align-end justify-space-between pt-4 px-2" style="height: 150px; min-width: 550px;">
          <div
            v-for="(h, idx) in formattedHours"
            :key="h.hour"
            class="d-flex flex-column align-center mx-1"
            style="min-width: 32px; flex: 1;"
          >
            <div class="caption font-weight-bold mb-1 tabular-num" style="font-size: 10px;">
              {{ h.count > 0 ? h.count : '' }}
            </div>
            <v-tooltip top>
              <template v-slot:activator="{ on, attrs }">
                <div
                  v-bind="attrs"
                  v-on="on"
                  class="rounded-t-lg peak-bar"
                  :class="{ 'peak-bar--highlight': h.isPeak }"
                  :style="{
                    width: '100%',
                    maxWidth: '28px',
                    height: (barsAnimated ? Math.max(6, h.heightPercent) : 6) + 'px',
                    backgroundColor: h.isPeak ? '#f5820d' : '#0f4c3a',
                    opacity: h.count === 0 ? 0.2 : 1,
                    transitionDelay: (idx * 25) + 'ms'
                  }"
                ></div>
              </template>
              <span>
                Jam {{ String(h.hour).padStart(2, '0') }}:00 · {{ h.count }} transaksi (Rp {{ h.total.toLocaleString('id-ID') }})
              </span>
            </v-tooltip>
            <div class="caption grey--text mt-1" style="font-size: 10px;">
              {{ String(h.hour).padStart(2, '0') }}
            </div>
          </div>
        </div>
      </div>
    </v-card>

    <!-- Grid 2 Kolom: Produk Terlaris & Kategori/Platform -->
    <v-row class="mb-4">
      <v-col cols="12" md="6" class="mb-3 mb-md-0">
        <v-card flat outlined class="pa-4 rounded-xl h-100 kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="subtitle-1 font-weight-bold">Produk Terlaris &amp; Profitabilitas</div>
          <div class="caption grey--text mb-3">Top produk &amp; bahan terjual berdasarkan omzet ({{ period }})</div>
          <div v-if="topProducts.length === 0" class="text-center py-6 grey--text body-2">
            Belum ada data penjualan pada periode ini.
          </div>
          <div
            v-for="(item, idx) in topProducts"
            :key="item.unique_key || ((item.source_type || 'prod') + '-' + (item.id || idx))"
            class="d-flex justify-space-between align-center py-2 product-row"
            :style="{ borderBottom: '1px solid ' + ($vuetify.theme.dark ? '#2d2d2d' : '#f0f0f0') }"
          >
            <div class="d-flex align-center">
              <v-avatar
                size="28"
                :color="idx < 3 ? '#0f4c3a' : ($vuetify.theme.dark ? '#2d2d2d' : 'grey lighten-3')"
                :dark="idx < 3"
                class="mr-3 caption font-weight-bold rank-badge"
              >
                {{ idx + 1 }}
              </v-avatar>
              <div>
                <div class="d-flex align-center">
                  <span class="body-2 font-weight-bold text-truncate" style="max-width: 150px;">{{ item.title }}</span>
                  <v-chip
                    v-if="item.source_type === 'raw_material'"
                    x-small
                    :color="$vuetify.theme.dark ? 'teal darken-4' : 'teal lighten-5'"
                    :class="$vuetify.theme.dark ? 'teal--text text--lighten-3' : 'teal--text'"
                    class="font-weight-bold ml-1"
                  >
                    BAHAN
                  </v-chip>
                </div>
                <div class="caption grey--text">
                  {{ Number(item.sold_qty || 0) }} terjual ·
                  <span class="teal--text text--lighten-2 font-weight-medium">
                    Laba Rp {{ Number(item.profit || 0).toLocaleString('id-ID') }}
                  </span>
                </div>
              </div>
            </div>
            <div class="text-right">
              <div class="body-2 font-weight-bold tabular-num">Rp {{ Number(item.revenue || 0).toLocaleString('id-ID') }}</div>
              <div class="caption grey--text">
                Margin {{ item.revenue > 0 ? Math.round((item.profit / item.revenue) * 100) : 0 }}%
              </div>
            </div>
          </div>
        </v-card>
      </v-col>

      <v-col cols="12" md="6">
        <v-card flat outlined class="pa-4 rounded-xl mb-4 kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="subtitle-1 font-weight-bold">Penjualan per Kategori</div>
          <div class="caption grey--text mb-3">Kontribusi omzet tiap kategori</div>
          <div v-if="categoryBreakdown.length === 0" class="text-center py-4 grey--text body-2">
            Belum ada data kategori pada periode ini.
          </div>
          <div v-for="cat in categoryBreakdown" :key="cat.name" class="mb-3">
            <div class="d-flex justify-space-between body-2 mb-1">
              <span class="font-weight-medium">{{ cat.name }} ({{ cat.qty }} item)</span>
              <span class="tabular-num">Rp {{ cat.revenue.toLocaleString('id-ID') }} · <strong>{{ cat.percent }}%</strong></span>
            </div>
            <v-progress-linear
              :value="barsAnimated ? cat.percent : 0"
              color="#0f4c3a"
              height="8"
              rounded
            ></v-progress-linear>
          </div>
        </v-card>

        <v-card flat outlined class="pa-4 rounded-xl kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
          <div class="subtitle-1 font-weight-bold">Channel &amp; Metode Pembayaran</div>
          <div class="caption grey--text mb-3">Komposisi transaksi masuk</div>
          <div v-if="paymentBreakdown.length === 0" class="text-center py-4 grey--text body-2">
            Belum ada transaksi pada periode ini.
          </div>
          <div v-for="pm in paymentBreakdown" :key="pm.method" class="mb-3">
            <div class="d-flex justify-space-between body-2 mb-1">
              <span class="font-weight-medium">{{ pm.method }} ({{ pm.count }}x)</span>
              <span class="tabular-num">Rp {{ pm.total.toLocaleString('id-ID') }} · <strong>{{ pm.percent }}%</strong></span>
            </div>
            <v-progress-linear
              :value="barsAnimated ? pm.percent : 0"
              color="#f5820d"
              height="8"
              rounded
            ></v-progress-linear>
          </div>

          <v-divider v-if="platformBreakdown.length > 0" class="my-3"></v-divider>
          <div v-for="pl in platformBreakdown" :key="pl.platform" class="d-flex justify-space-between caption py-1">
            <span class="font-weight-bold grey--text">{{ pl.platform }}</span>
            <span class="tabular-num">{{ pl.count }} order · Rp {{ Number(pl.total || 0).toLocaleString('id-ID') }}</span>
          </div>
        </v-card>
      </v-col>
    </v-row>

    <!-- Peringatan Stok Menipis (Bahan Baku & Produk Retail) -->
    <v-card flat outlined class="pa-4 rounded-xl kpi-card" :color="$vuetify.theme.dark ? '#1e1e1e' : 'white'">
      <div class="d-flex flex-wrap justify-space-between align-center mb-2">
        <div class="mb-1 mb-md-0">
          <div class="subtitle-1 font-weight-bold">Peringatan Stok Menipis</div>
          <div class="caption grey--text">Bahan baku di bawah batas minimum &amp; produk retail stok &le; 5</div>
        </div>
        <div>
          <v-btn text small color="#0f4c3a" to="/bahan-baku" class="mr-1">Bahan Baku</v-btn>
          <v-btn text small color="#0f4c3a" to="/produk">Produk</v-btn>
        </div>
      </div>

      <div v-if="lowStocks.length === 0 && lowRetailProducts.length === 0" class="text-center py-6 grey--text body-2">
        Semua stok bahan baku dan produk retail masih aman.
      </div>
      <div v-else class="mt-3">
        <v-chip
          v-for="rm in lowStocks"
          :key="'rm-' + rm.id"
          :color="$vuetify.theme.dark ? 'red darken-4' : 'red lighten-5'"
          :class="$vuetify.theme.dark ? 'red--text text--lighten-3' : 'red--text'"
          class="mr-2 mb-2 font-weight-medium alert-chip"
          small
        >
          <v-icon left x-small :color="$vuetify.theme.dark ? 'red lighten-3' : 'red'">mdi-flask-outline</v-icon>
          {{ rm.name }}: {{ rm.stock }} {{ rm.unit }} (Min: {{ rm.min_stock }})
        </v-chip>
        <v-chip
          v-for="pr in lowRetailProducts"
          :key="'pr-' + pr.id"
          :color="$vuetify.theme.dark ? 'amber darken-4' : 'orange lighten-5'"
          :class="$vuetify.theme.dark ? 'amber--text text--lighten-3' : 'orange--text text--darken-4'"
          class="mr-2 mb-2 font-weight-medium alert-chip"
          small
        >
          <v-icon left x-small :color="$vuetify.theme.dark ? 'amber lighten-3' : 'orange darken-3'">mdi-package-variant</v-icon>
          {{ pr.title }}: sisa {{ pr.stock }} {{ pr.unit || 'pcs' }}
        </v-chip>
      </div>
    </v-card>
  </v-container>
</template>

<script>
import apiClient from '@/services/api';

const DEFAULT_MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

export default {
  name: 'AnalyticsView',
  data: () => ({
    period: '30 hari',
    selectedYear: new Date().getFullYear(),
    chartMetric: 'total',
    monthlyMetric: 'net_profit',
    hoveredDayIndex: null,
    isLoading: false,
    errorMessage: '',
    analyticsData: null,
    isAiLoading: false,
    aiError: '',
    aiAnalysis: null,
    barsAnimated: false,
    chartNonce: 0,
    animatedTodayRevenue: 0,
    animatedTransactions: 0,
    animatedAvgTransaction: 0,
    animatedNetSales: 0,
    animatedHpp: 0,
    animatedGrossProfit: 0,
    animatedTotalValuation: 0,
    rafIds: [],
    requestSeq: 0,
  }),
  computed: {
    periodDays() {
      return parseInt(this.period, 10) || 30;
    },
    chartKey() {
      return `${this.periodDays}-${this.chartMetric}-${this.chartNonce}`;
    },
    yearOptions() {
      const currentYr = new Date().getFullYear();
      const fromApi = this.analyticsData && Array.isArray(this.analyticsData.available_years)
        ? this.analyticsData.available_years.map((y) => Number(y))
        : [];
      const merged = Array.from(new Set([currentYr, this.selectedYear, ...fromApi])).filter(Boolean);
      return merged.sort((a, b) => b - a);
    },
    todayData() {
      const today = this.analyticsData && this.analyticsData.today ? this.analyticsData.today : {};
      return {
        revenue: Number(today.revenue || 0),
        orders: Number(today.orders || 0),
        avg_basket: Number(today.avg_basket || 0),
      };
    },
    kpiData() {
      const kpi = this.analyticsData && this.analyticsData.kpi ? this.analyticsData.kpi : {};
      return {
        net_sales: Number(kpi.net_sales || 0),
        net_sales_growth: Number(kpi.net_sales_growth || 0),
        transactions: Number(kpi.transactions || 0),
        transactions_growth: Number(kpi.transactions_growth || 0),
        hpp: Number(kpi.hpp || 0),
        total_discount: Number(kpi.total_discount || 0),
        total_tax_deduction: Number(kpi.total_tax_deduction || 0),
        items_sold: Number(kpi.items_sold || 0),
        gross_profit: Number(kpi.gross_profit || 0),
        profit_growth: Number(kpi.profit_growth || 0),
        margin_percent: Number(kpi.margin_percent || 0),
        avg_transaction: Number(kpi.avg_transaction || 0),
        total_bill: Number(kpi.total_bill || 0),
      };
    },
    apiGrowthMetrics() {
      return this.analyticsData && this.analyticsData.growth_metrics
        ? this.analyticsData.growth_metrics
        : null;
    },
    hppRatioPercent() {
      if (this.apiGrowthMetrics && this.apiGrowthMetrics.ratios) {
        return Number(this.apiGrowthMetrics.ratios.hpp_to_sales_percent || 0);
      }
      if (!this.kpiData.net_sales) return 0;
      return Math.round((this.kpiData.hpp / this.kpiData.net_sales) * 1000) / 10;
    },
    aovDiffPercent() {
      if (this.apiGrowthMetrics && this.apiGrowthMetrics.ratios) {
        return Number(this.apiGrowthMetrics.ratios.aov_diff_percent || 0);
      }
      if (!this.kpiData.avg_transaction) return 0;
      return Math.round(((this.todayData.avg_basket - this.kpiData.avg_transaction) / this.kpiData.avg_transaction) * 1000) / 10;
    },
    stockToSalesRatio() {
      if (this.apiGrowthMetrics && this.apiGrowthMetrics.ratios) {
        return Number(this.apiGrowthMetrics.ratios.stock_to_sales_ratio || 0);
      }
      if (!this.kpiData.net_sales) return 0;
      return Math.round((this.inventoryValuation.total_valuation / this.kpiData.net_sales) * 100) / 100;
    },
    totalLowStockCount() {
      return this.lowStocks.length + this.lowRetailProducts.length;
    },
    peakHourLabel() {
      const peak = this.formattedHours.find((h) => h.isPeak);
      if (!peak) return '-';
      return `${String(peak.hour).padStart(2, '0')}:00 (${peak.count} trx)`;
    },
    businessGrowthInsight() {
      const salesGrowth = this.kpiData.net_sales_growth;
      const profitGrowth = this.kpiData.profit_growth;
      const margin = this.kpiData.margin_percent;
      const topProduct = this.topProducts[0] || null;
      const topChannel = this.platformBreakdown[0] || this.paymentBreakdown[0] || null;

      let statusLabel = 'Perkembangan Stabil';
      let chipColor = this.$vuetify.theme.dark ? 'teal darken-4' : 'teal lighten-5';
      let chipText = this.$vuetify.theme.dark ? 'teal--text text--lighten-3' : 'teal--text';
      let diagnosisText = `Penjualan bersih berada di Rp ${this.kpiData.net_sales.toLocaleString('id-ID')} dengan net margin ${margin}% dan rasio HPP ${this.hppRatioPercent}%.`;

      if (salesGrowth > 0 && profitGrowth >= 0 && margin >= 30) {
        statusLabel = 'Pertumbuhan Sehat & Siap Scale-Up';
        chipColor = this.$vuetify.theme.dark ? 'green darken-4' : 'green lighten-5';
        chipText = this.$vuetify.theme.dark ? 'green--text text--lighten-3' : 'green--text';
        diagnosisText = `Omzet naik ${salesGrowth}% dan net profit tumbuh ${profitGrowth}% dengan margin sehat ${margin}%. Pertumbuhan berjalan berkualitas karena laba bersih ikut naik.`;
      } else if (salesGrowth > 0 && profitGrowth < 0) {
        statusLabel = 'Omzet Naik, Margin Tertekan';
        chipColor = this.$vuetify.theme.dark ? 'amber darken-4' : 'orange lighten-5';
        chipText = this.$vuetify.theme.dark ? 'amber--text text--lighten-3' : 'orange--text text--darken-4';
        diagnosisText = `Penjualan bersih tumbuh ${salesGrowth}%, tetapi net profit turun ${Math.abs(profitGrowth)}%. HPP (${this.hppRatioPercent}%), potongan promo, atau biaya channel mulai menggerus laba.`;
      } else if (salesGrowth < 0 || profitGrowth < 0) {
        statusLabel = 'Perlu Penajaman & Evaluasi';
        chipColor = this.$vuetify.theme.dark ? 'red darken-4' : 'red lighten-5';
        chipText = this.$vuetify.theme.dark ? 'red--text text--lighten-3' : 'red--text';
        diagnosisText = `Terjadi perlambatan tren (${salesGrowth >= 0 ? '+' : ''}${salesGrowth}% omzet, ${profitGrowth >= 0 ? '+' : ''}${profitGrowth}% profit). Perlu fokus ulang ke produk bermargin tinggi dan efisiensi stok.`;
      }

      const steps = [];
      if (topProduct) {
        steps.push(`pertajam penjualan item unggulan "${topProduct.title}" lewat bundling untuk menaikkan AOV`);
      } else {
        steps.push('dorong bundling produk bermargin ≥ 30% untuk menaikkan nilai keranjang (AOV)');
      }

      if (topChannel) {
        const chName = topChannel.platform || topChannel.method;
        steps.push(`optimalkan channel terkuat (${chName})`);
      }

      if (this.totalLowStockCount > 0) {
        steps.push(`segera restock ${this.totalLowStockCount} item kritis agar pertumbuhan tidak tertahan stockout`);
      } else if (this.stockToSalesRatio > 1.2) {
        steps.push('kurangi stok lambat laku agar modal kas lebih cepat berputar');
      }

      return {
        statusLabel,
        chipColor,
        chipText,
        diagnosisText,
        sharpeningAction: steps.join('; ').replace(/^./, (c) => c.toUpperCase()) + '.',
      };
    },
    monthlyTrend() {
      if (this.analyticsData && Array.isArray(this.analyticsData.monthly_trend) && this.analyticsData.monthly_trend.length > 0) {
        return this.analyticsData.monthly_trend.map((m, idx) => ({
          month: Number(m.month || idx + 1),
          label: m.label || DEFAULT_MONTHS[idx] || `Bln ${idx + 1}`,
          transactions: Number(m.transactions || 0),
          net_sales: Number(m.net_sales || 0),
          total_cost: Number(m.total_cost || 0),
          net_profit: Number(m.net_profit || 0),
        }));
      }
      return DEFAULT_MONTHS.map((label, idx) => ({
        month: idx + 1,
        label,
        transactions: 0,
        net_sales: 0,
        total_cost: 0,
        net_profit: 0,
      }));
    },
    annualTotals() {
      return this.monthlyTrend.reduce(
        (acc, m) => {
          acc.net_sales += m.net_sales;
          acc.total_cost += m.total_cost;
          acc.net_profit += m.net_profit;
          return acc;
        },
        { net_sales: 0, total_cost: 0, net_profit: 0 }
      );
    },
    bestMonth() {
      if (this.monthlyTrend.length === 0) {
        return { label: '-', net_profit: 0, net_sales: 0, total_cost: 0 };
      }
      return [...this.monthlyTrend].sort(
        (a, b) => Number(b[this.monthlyMetric] || 0) - Number(a[this.monthlyMetric] || 0)
      )[0];
    },
    formattedMonthlyTrend() {
      const metric = this.monthlyMetric;
      const maxAbs = Math.max(
        ...this.monthlyTrend.map((m) => Math.abs(Number(m[metric] || 0))),
        0
      );
      const colorMap = {
        net_profit: '#0f4c3a',
        net_sales: '#1976d2',
        total_cost: '#f5820d',
      };

      return this.monthlyTrend.map((m) => {
        const val = Number(m[metric] || 0);
        return {
          ...m,
          value: val,
          heightPercent: maxAbs > 0 ? Math.round((Math.abs(val) / maxAbs) * 115) : 0,
          barColor: colorMap[metric] || '#0f4c3a',
        };
      });
    },
    quarterlySummary() {
      if (
        this.apiGrowthMetrics &&
        Array.isArray(this.apiGrowthMetrics.quarterly_summary) &&
        this.apiGrowthMetrics.quarterly_summary.length === 4
      ) {
        return this.apiGrowthMetrics.quarterly_summary.map((q) => ({
          quarter: q.quarter,
          monthsLabel: q.months_label,
          net_sales: Number(q.net_sales || 0),
          total_cost: Number(q.total_cost || 0),
          net_profit: Number(q.net_profit || 0),
          transactions: Number(q.transactions || 0),
          marginPercent: Number(q.margin || 0),
          hasActivity: Boolean(q.has_activity),
          qoqPercent: q.qoq_percent !== null && q.qoq_percent !== undefined ? Number(q.qoq_percent) : null,
        }));
      }

      const source = Array.isArray(this.monthlyTrend) ? this.monthlyTrend : [];
      const defs = [
        { quarter: 'Q1', monthsLabel: 'Jan–Mar', indices: [0, 1, 2] },
        { quarter: 'Q2', monthsLabel: 'Apr–Jun', indices: [3, 4, 5] },
        { quarter: 'Q3', monthsLabel: 'Jul–Sep', indices: [6, 7, 8] },
        { quarter: 'Q4', monthsLabel: 'Okt–Des', indices: [9, 10, 11] },
      ];

      const rawQuarters = defs.map((def) => {
        const items = def.indices.map((i) => source[i] || {});
        const netSales = items.reduce((sum, m) => sum + Number(m.net_sales || 0), 0);
        const totalCost = items.reduce((sum, m) => sum + Number(m.total_cost || 0), 0);
        const netProfit = items.reduce((sum, m) => {
          if (m.net_profit !== undefined && m.net_profit !== null) {
            return sum + Number(m.net_profit || 0);
          }
          return sum + (Number(m.net_sales || 0) - Number(m.total_cost || 0));
        }, 0);
        const transactions = items.reduce((sum, m) => sum + Number(m.transactions || 0), 0);
        const marginPercent = netSales > 0 ? Math.round((netProfit / netSales) * 1000) / 10 : 0;

        return {
          quarter: def.quarter,
          monthsLabel: def.monthsLabel,
          net_sales: netSales,
          total_cost: totalCost,
          net_profit: netProfit,
          transactions,
          marginPercent,
          hasActivity: transactions > 0 || netSales !== 0 || totalCost !== 0 || netProfit !== 0,
        };
      });

      return rawQuarters.map((q, idx) => {
        if (idx === 0) {
          return { ...q, qoqPercent: null };
        }
        const prev = rawQuarters[idx - 1];
        if (!prev || prev.net_profit === 0) {
          return { ...q, qoqPercent: null };
        }
        const diffRatio = ((q.net_profit - prev.net_profit) / Math.abs(prev.net_profit)) * 100;
        return {
          ...q,
          qoqPercent: Math.round(diffRatio * 10) / 10,
        };
      });
    },
    quarterlyChartBars() {
      const list = Array.isArray(this.quarterlySummary) ? this.quarterlySummary : [];
      const maxVal = Math.max(
        1,
        ...list.flatMap((q) => [
          Math.abs(Number(q.net_sales || 0)),
          Math.abs(Number(q.total_cost || 0)),
          Math.abs(Number(q.net_profit || 0)),
        ])
      );

      const maxBarHeight = 132;
      const chartWidth = 752;
      const startX = 24;
      const slotWidth = chartWidth / 4;
      const barWidth = 34;
      const gap = 8;
      const groupWidth = barWidth * 3 + gap * 2;

      return list.map((q, idx) => {
        const groupLeft = startX + idx * slotWidth + (slotWidth - groupWidth) / 2;
        const xSales = Math.round(groupLeft);
        const xCost = Math.round(groupLeft + barWidth + gap);
        const xProfit = Math.round(groupLeft + (barWidth + gap) * 2);

        const hSales = q.net_sales > 0 ? Math.max(4, Math.round((Math.abs(q.net_sales) / maxVal) * maxBarHeight)) : 2;
        const hCost = q.total_cost > 0 ? Math.max(4, Math.round((Math.abs(q.total_cost) / maxVal) * maxBarHeight)) : 2;
        const hProfit = q.net_profit !== 0 ? Math.max(4, Math.round((Math.abs(q.net_profit) / maxVal) * maxBarHeight)) : 2;

        return {
          ...q,
          barWidth,
          xSales,
          xCost,
          xProfit,
          centerX: Math.round(groupLeft + groupWidth / 2),
          hSales,
          hCost,
          hProfit,
        };
      });
    },
    quarterForecast() {
      const quarters = this.quarterlySummary;
      const activeQuarters = quarters.filter((q) => q.hasActivity);
      const currentQ = activeQuarters.length > 0
        ? activeQuarters[activeQuarters.length - 1]
        : quarters[quarters.length - 1];

      const prevIndex = quarters.findIndex((q) => q.quarter === currentQ.quarter) - 1;
      const prevQ = prevIndex >= 0 ? quarters[prevIndex] : null;

      const avgMonthlyProfit = this.apiGrowthMetrics && this.apiGrowthMetrics.quarter_forecast
        ? Number(this.apiGrowthMetrics.quarter_forecast.avg_monthly_profit || 0)
        : Math.round(currentQ.net_profit / 3);
      const estimatedNextMonthProfit = this.apiGrowthMetrics && this.apiGrowthMetrics.quarter_forecast
        ? Number(this.apiGrowthMetrics.quarter_forecast.estimated_next_month_profit || 0)
        : Math.round(avgMonthlyProfit * (1 + (Math.max(-50, Math.min(50, currentQ.qoqPercent || 0)) / 100) * 0.25));

      let trendLabel = 'Tren Stabil';
      let analysisText = `Pada ${currentQ.quarter} (${currentQ.monthsLabel}), net profit setelah HPP tercatat Rp ${currentQ.net_profit.toLocaleString('id-ID')} (rata-rata Rp ${avgMonthlyProfit.toLocaleString('id-ID')}/bulan). Pertahankan porsi margin ${currentQ.marginPercent}% dan pantau kenaikan HPP untuk bulan berikutnya.`;

      if (prevQ && prevQ.hasActivity) {
        const diff = currentQ.net_profit - prevQ.net_profit;
        const absDiff = Math.abs(diff).toLocaleString('id-ID');

        if (diff > 0) {
          trendLabel = 'Tren Naik (Positif)';
          analysisText = `Net profit 3 bulanan meningkat Rp ${absDiff} (${currentQ.qoqPercent >= 0 ? '+' + currentQ.qoqPercent + '%' : currentQ.qoqPercent + '%'}) dari ${prevQ.quarter} ke ${currentQ.quarter}. Untuk bulan ke depan, jaga stok produk terlaris dan pertahankan margin ${currentQ.marginPercent}% agar HPP tidak menggerus laba.`;
        } else if (diff < 0) {
          trendLabel = 'Tren Turun (Perlu Evaluasi)';
          analysisText = `Net profit 3 bulanan turun Rp ${absDiff} (${currentQ.qoqPercent}%) dibanding ${prevQ.quarter}. Untuk bulan ke depan, evaluasi kenaikan HPP terhadap harga jual dan fokuskan promosi/operasional pada item dengan margin terbaik.`;
        }
      }

      return {
        referenceQuarter: currentQ.quarter,
        avgMonthlyProfit,
        estimatedNextMonthProfit,
        trendLabel,
        analysisText,
      };
    },
    inventoryValuation() {
      const val = this.analyticsData && this.analyticsData.inventory_valuation
        ? this.analyticsData.inventory_valuation
        : {};
      return {
        total_valuation: Number(val.total_valuation || 0),
        raw_material_valuation: Number(val.raw_material_valuation || 0),
        raw_material_count: Number(val.raw_material_count || 0),
        non_recipe_product_valuation: Number(val.non_recipe_product_valuation || 0),
        non_recipe_product_count: Number(val.non_recipe_product_count || 0),
      };
    },
    dailyTrend() {
      return this.analyticsData && Array.isArray(this.analyticsData.daily_trend)
        ? this.analyticsData.daily_trend
        : [];
    },
    chartValues() {
      return this.dailyTrend.map((d) => Number(d[this.chartMetric] || 0));
    },
    peakDay() {
      if (this.dailyTrend.length === 0) return { label: '-', total: 0, profit: 0 };
      return [...this.dailyTrend].sort(
        (a, b) => Number(b[this.chartMetric] || 0) - Number(a[this.chartMetric] || 0)
      )[0];
    },
    dailyAverage() {
      if (this.dailyTrend.length === 0) return 0;
      const sum = this.chartValues.reduce((a, b) => a + b, 0);
      return Math.round(sum / this.dailyTrend.length);
    },
    dailyChartPoints() {
      const list = this.dailyTrend;
      if (!list.length) return [];

      const values = list.map((d) => Number(d[this.chartMetric] || 0));
      const minVal = Math.min(0, ...values);
      const maxVal = Math.max(0, ...values);
      const range = maxVal - minVal;

      const padX = 12;
      const padTop = 24;
      const padBottom = 24;
      const width = 800 - padX * 2;
      const height = 180 - padTop - padBottom;
      const baselineY = padTop + height;

      return list.map((item, idx) => {
        const val = Number(item[this.chartMetric] || 0);
        const ratioX = list.length === 1 ? 0.5 : idx / (list.length - 1);
        const y = range > 0
          ? padTop + height - ((val - minVal) / range) * height
          : baselineY - 4;

        return {
          x: Number((padX + ratioX * width).toFixed(2)),
          y: Number(Math.max(padTop, Math.min(baselineY, y)).toFixed(2)),
          data: item,
        };
      });
    },
    dailyChartLinePath() {
      const pts = this.dailyChartPoints;
      if (!pts.length) return '';
      if (pts.length === 1) return `M ${pts[0].x - 12} ${pts[0].y} L ${pts[0].x + 12} ${pts[0].y}`;

      let d = `M ${pts[0].x} ${pts[0].y}`;
      for (let i = 0; i < pts.length - 1; i++) {
        const p0 = pts[i === 0 ? i : i - 1];
        const p1 = pts[i];
        const p2 = pts[i + 1];
        const p3 = pts[i + 2 < pts.length ? i + 2 : i + 1];

        const cp1x = p1.x + (p2.x - p0.x) / 6;
        const cp1y = p1.y + (p2.y - p0.y) / 6;
        const cp2x = p2.x - (p3.x - p1.x) / 6;
        const cp2y = p2.y - (p3.y - p1.y) / 6;

        d += ` C ${cp1x.toFixed(2)} ${cp1y.toFixed(2)}, ${cp2x.toFixed(2)} ${cp2y.toFixed(2)}, ${p2.x} ${p2.y}`;
      }
      return d;
    },
    dailyChartAreaPath() {
      const pts = this.dailyChartPoints;
      if (!pts.length || !this.dailyChartLinePath) return '';
      const last = pts[pts.length - 1];
      const first = pts[0];
      return `${this.dailyChartLinePath} L ${last.x} 156 L ${first.x} 156 Z`;
    },
    activeDailyCoords() {
      if (this.hoveredDayIndex === null) return null;
      return this.dailyChartPoints[this.hoveredDayIndex] || null;
    },
    activeDailyPoint() {
      return this.activeDailyCoords ? this.activeDailyCoords.data : null;
    },
    dailyTooltipStyle() {
      if (!this.activeDailyCoords) return {};
      const pctX = (this.activeDailyCoords.x / 800) * 100;
      let translateX = '-50%';
      if (pctX < 18) translateX = '-10%';
      else if (pctX > 82) translateX = '-90%';

      return {
        left: `${pctX}%`,
        transform: `translateX(${translateX})`,
      };
    },
    peakHours() {
      return this.analyticsData && Array.isArray(this.analyticsData.peak_hours)
        ? this.analyticsData.peak_hours
        : [];
    },
    formattedHours() {
      const mapHours = {};
      let maxCount = 0;
      let startHour = 8;
      let endHour = 22;

      this.peakHours.forEach((h) => {
        const hourNum = Number(h.hour);
        const countNum = Number(h.count || 0);
        const totalNum = Number(h.total || 0);
        mapHours[hourNum] = { count: countNum, total: totalNum };
        if (countNum > maxCount) maxCount = countNum;
        if (countNum > 0 && hourNum < startHour) startHour = hourNum;
        if (countNum > 0 && hourNum > endHour) endHour = hourNum;
      });

      const hours = [];
      for (let i = startHour; i <= endHour; i++) {
        const entry = mapHours[i] || { count: 0, total: 0 };
        hours.push({
          hour: i,
          count: entry.count,
          total: entry.total,
          heightPercent: maxCount > 0 ? Math.round((entry.count / maxCount) * 100) : 0,
          isPeak: maxCount > 0 && entry.count === maxCount,
        });
      }
      return hours;
    },
    topProducts() {
      return this.analyticsData && Array.isArray(this.analyticsData.top_products)
        ? this.analyticsData.top_products
        : [];
    },
    categoryBreakdown() {
      const list = this.analyticsData && Array.isArray(this.analyticsData.category_share)
        ? this.analyticsData.category_share
        : [];
      const totalCategoryRev = list.reduce((sum, item) => sum + Number(item.revenue || 0), 0);

      return list.map((item) => {
        const rev = Number(item.revenue || 0);
        return {
          name: item.name,
          qty: Number(item.qty || 0),
          revenue: rev,
          percent: totalCategoryRev > 0 ? Math.round((rev / totalCategoryRev) * 100) : 0,
        };
      });
    },
    paymentBreakdown() {
      const list = this.analyticsData && Array.isArray(this.analyticsData.payment_methods)
        ? this.analyticsData.payment_methods
        : [];
      const totalPayment = list.reduce((sum, item) => sum + Number(item.total || 0), 0);

      return list.map((item) => {
        const total = Number(item.total || 0);
        return {
          method: item.payment_method || 'Lainnya',
          total,
          count: Number(item.count || 0),
          percent: totalPayment > 0 ? Math.round((total / totalPayment) * 100) : 0,
        };
      });
    },
    platformBreakdown() {
      return this.analyticsData && Array.isArray(this.analyticsData.platform_share)
        ? this.analyticsData.platform_share
        : [];
    },
    lowStocks() {
      return this.analyticsData && Array.isArray(this.analyticsData.low_stocks)
        ? this.analyticsData.low_stocks
        : [];
    },
    lowRetailProducts() {
      return this.analyticsData && Array.isArray(this.analyticsData.low_retail_products)
        ? this.analyticsData.low_retail_products
        : [];
    },
    aiHealthChipColor() {
      const st = this.aiAnalysis && this.aiAnalysis.tingkat_kesehatan;
      if (st === 'Sangat Sehat') return this.$vuetify.theme.dark ? 'green darken-4' : 'green lighten-5';
      if (st === 'Kritis') return this.$vuetify.theme.dark ? 'red darken-4' : 'red lighten-5';
      return this.$vuetify.theme.dark ? 'amber darken-4' : 'orange lighten-5';
    },
    aiHealthChipText() {
      const st = this.aiAnalysis && this.aiAnalysis.tingkat_kesehatan;
      if (st === 'Sangat Sehat') return this.$vuetify.theme.dark ? 'green--text text--lighten-3' : 'green--text';
      if (st === 'Kritis') return this.$vuetify.theme.dark ? 'red--text text--lighten-3' : 'red--text';
      return this.$vuetify.theme.dark ? 'amber--text text--lighten-3' : 'orange--text text--darken-4';
    },

        yearlyProfitTrend() {
      const fromApi = this.analyticsData && Array.isArray(this.analyticsData.yearly_trend)
        ? this.analyticsData.yearly_trend
        : [];

      if (fromApi.length > 0) {
        return [...fromApi]
          .map((item) => {
            const netSales = Number(item.net_sales || 0);
            const totalCost = Number(item.total_cost || 0);
            const netProfit = item.net_profit !== undefined && item.net_profit !== null
              ? Number(item.net_profit)
              : (netSales - totalCost);
            return {
              year: Number(item.year),
              transactions: Number(item.transactions || 0),
              net_sales: netSales,
              total_cost: totalCost,
              net_profit: netProfit,
              margin: netSales > 0 ? Math.round((netProfit / netSales) * 1000) / 10 : 0,
            };
          })
          .sort((a, b) => a.year - b.year);
      }

      // Fallback otomatis jika API belum mengirim yearly_trend:
      // tetap tampilkan tahun yang sedang dipilih dari annualTotals
      const currentTransactions = this.monthlyTrend.reduce((sum, m) => sum + Number(m.transactions || 0), 0);
      const ns = this.annualTotals.net_sales;
      const np = this.annualTotals.net_profit;
      return [
        {
          year: Number(this.selectedYear),
          transactions: currentTransactions,
          net_sales: ns,
          total_cost: this.annualTotals.total_cost,
          net_profit: np,
          margin: ns > 0 ? Math.round((np / ns) * 1000) / 10 : 0,
        },
      ];
    },
    formattedYearlyTrend() {
      const list = this.yearlyProfitTrend;
      const maxAbs = Math.max(...list.map((y) => Math.abs(y.net_profit)), 0);

      return list.map((yr, idx) => {
        let yoyPercent = null;
        if (idx > 0) {
          const prev = list[idx - 1];
          if (prev && prev.net_profit !== 0) {
            const ratio = ((yr.net_profit - prev.net_profit) / Math.abs(prev.net_profit)) * 100;
            yoyPercent = Math.round(ratio * 10) / 10;
          }
        }
        return {
          ...yr,
          yoyPercent,
          heightPercent: maxAbs > 0 ? Math.round((Math.abs(yr.net_profit) / maxAbs) * 115) : 0,
        };
      });
    },
    yearlySummaryStats() {
      const list = this.yearlyProfitTrend;
      if (!list.length) {
        return {
          totalProfit: 0,
          avgProfit: 0,
          avgMargin: 0,
          bestYear: { year: this.selectedYear, net_profit: 0, margin: 0 },
        };
      }
      const totalProfit = list.reduce((sum, y) => sum + y.net_profit, 0);
      const totalSales = list.reduce((sum, y) => sum + y.net_sales, 0);
      const avgProfit = Math.round(totalProfit / list.length);
      const avgMargin = totalSales > 0 ? Math.round((totalProfit / totalSales) * 1000) / 10 : 0;
      const bestYear = [...list].sort((a, b) => b.net_profit - a.net_profit)[0];

      return {
        totalProfit,
        avgProfit,
        avgMargin,
        bestYear,
      };
    },
    yearlyGrowthChip() {
      const active = this.formattedYearlyTrend.find((y) => y.year === Number(this.selectedYear))
        || this.formattedYearlyTrend[this.formattedYearlyTrend.length - 1];

      if (!active || active.yoyPercent === null) {
        return {
          label: `Tahun ${active ? active.year : this.selectedYear}`,
          color: this.$vuetify.theme.dark ? 'teal darken-4' : 'teal lighten-5',
          textClass: this.$vuetify.theme.dark ? 'teal--text text--lighten-3' : 'teal--text',
        };
      }
      const isUp = active.yoyPercent >= 0;
      return {
        label: `YoY ${active.year}: ${isUp ? '+' : ''}${active.yoyPercent}%`,
        color: this.$vuetify.theme.dark
          ? (isUp ? 'green darken-4' : 'red darken-4')
          : (isUp ? 'green lighten-5' : 'red lighten-5'),
        textClass: this.$vuetify.theme.dark
          ? (isUp ? 'green--text text--lighten-3' : 'red--text text--lighten-3')
          : (isUp ? 'green--text' : 'red--text'),
      };
    },

  },
  watch: {
    chartMetric() {
      this.hoveredDayIndex = null;
      this.chartNonce += 1;
    },
    period() {
      this.aiAnalysis = null;
      this.aiError = '';
    },
    selectedYear() {
      this.aiAnalysis = null;
      this.aiError = '';
    },
  },
  async created() {
    await this.loadAnalyticsData();
  },
  beforeDestroy() {
    this.clearAnimations();
  },
  methods: {
    formatCompactRp(val) {
      const num = Number(val || 0);
      const abs = Math.abs(num);
      const sign = num < 0 ? '-' : '';
      if (abs >= 1000000) {
        return `${sign}${(abs / 1000000).toFixed(1).replace(/\.0$/, '')}jt`;
      }
      if (abs >= 1000) {
        return `${sign}${Math.round(abs / 1000)}rb`;
      }
      return `${sign}${abs}`;
    },
    onDailyChartPointer(event) {
      const pts = this.dailyChartPoints;
      const wrap = this.$refs.dailyChartWrap;
      if (!pts.length || !wrap) return;

      const clientX = event.touches && event.touches.length
        ? event.touches[0].clientX
        : event.clientX;
      if (clientX === undefined) return;

      const rect = wrap.getBoundingClientRect();
      if (!rect.width) return;

      const relX = Math.max(0, Math.min(rect.width, clientX - rect.left));
      const svgX = (relX / rect.width) * 800;

      let closestIdx = 0;
      let minDist = Infinity;
      for (let i = 0; i < pts.length; i++) {
        const dist = Math.abs(pts[i].x - svgX);
        if (dist < minDist) {
          minDist = dist;
          closestIdx = i;
        }
      }
      this.hoveredDayIndex = closestIdx;
    },
    clearAnimations() {
      if (Array.isArray(this.rafIds)) {
        this.rafIds.forEach((id) => cancelAnimationFrame(id));
      }
      this.rafIds = [];
    },
    tweenNumber(propName, targetValue, duration = 650) {
      const startValue = Number(this[propName] || 0);
      const endValue = Number(targetValue || 0);
      if (startValue === endValue) {
        this[propName] = endValue;
        return;
      }

      const startTime = performance.now();
      const step = (now) => {
        const elapsed = now - startTime;
        const progress = Math.min(1, elapsed / duration);
        const eased = 1 - Math.pow(1 - progress, 3);
        this[propName] = Math.round(startValue + (endValue - startValue) * eased);

        if (progress < 1) {
          const rafId = requestAnimationFrame(step);
          this.rafIds.push(rafId);
        } else {
          this[propName] = endValue;
        }
      };

      const rafId = requestAnimationFrame(step);
      this.rafIds.push(rafId);
    },
    triggerVisualAnimations() {
      this.clearAnimations();
      this.barsAnimated = false;
      this.chartNonce += 1;

      this.tweenNumber('animatedTodayRevenue', this.todayData.revenue, 700);
      this.tweenNumber('animatedTransactions', this.kpiData.transactions, 550);
      this.tweenNumber('animatedAvgTransaction', this.kpiData.avg_transaction, 700);
      this.tweenNumber('animatedNetSales', this.kpiData.net_sales, 750);
      this.tweenNumber('animatedHpp', this.kpiData.hpp, 700);
      this.tweenNumber('animatedGrossProfit', this.kpiData.gross_profit, 750);
      this.tweenNumber('animatedTotalValuation', this.inventoryValuation.total_valuation, 750);

      this.$nextTick(() => {
        requestAnimationFrame(() => {
          this.barsAnimated = true;
        });
      });
    },
    async loadAnalyticsData() {
      const seq = ++this.requestSeq;
      this.isLoading = true;
      this.errorMessage = '';
      this.hoveredDayIndex = null;
      try {
        const res = await apiClient.get('/analytics/dashboard', {
          params: {
            days: this.periodDays,
            year: this.selectedYear,
            _t: Date.now(),
          },
        });
        if (seq !== this.requestSeq) return;

        this.analyticsData = res && res.data && res.data.data ? res.data.data : (res ? res.data : null);
        this.triggerVisualAnimations();
      } catch (err) {
        if (seq !== this.requestSeq) return;

        if (err && err.response && err.response.status === 401) {
          this.$store.commit('SET_AUTH', { token: null, user: null });
        } else {
          const serverMsg = err && err.response && err.response.data && err.response.data.message;
          this.errorMessage = serverMsg || 'Gagal memuat data analitik dari server.';
        }
      } finally {
        if (seq === this.requestSeq) {
          this.isLoading = false;
        }
      }
    },
   async runAiAnalysis(forceRefresh = false) {
      if (this.isAiLoading) return;
      this.isAiLoading = true;
      this.aiError = '';
      try {
        const res = await apiClient.post(
          '/analytics/ai-analysis',
          {
            days: this.periodDays,
            year: this.selectedYear,
            refresh: forceRefresh,
          },
          {
            timeout: 60000,
          }
        );
        const data = res && res.data && res.data.data ? res.data.data : null;
        if (!data) {
          throw new Error('Hasil analisis tidak diterima.');
        }
        this.aiAnalysis = data;
      } catch (err) {
        if (err && err.response && err.response.status === 401) {
          this.$store.commit('SET_AUTH', { token: null, user: null });
        } else {
          const msg = err && err.response && err.response.data && err.response.data.message;
          this.aiError = msg || (err && err.message) || 'Gagal menjalankan analisis AI.';
        }
      } finally {
        this.isAiLoading = false;
      }
    },

  },
};
</script>


<style scoped>
.analytics-page {
  overflow-x: hidden;
}

.tabular-num {
  font-variant-numeric: tabular-nums;
}

.anim-fade-down {
  animation: fadeDown 0.4s cubic-bezier(0.22, 1, 0.36, 1) both;
}

.anim-fade-up {
  animation: fadeUp 0.45s cubic-bezier(0.22, 1, 0.36, 1) both;
}

.anim-stagger {
  animation: fadeUp 0.45s cubic-bezier(0.22, 1, 0.36, 1) both;
  animation-delay: calc(var(--stagger, 0) * 65ms);
}

@keyframes fadeDown {
  from {
    opacity: 0;
    transform: translateY(-8px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

@keyframes fadeUp {
  from {
    opacity: 0;
    transform: translateY(10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.kpi-card {
  transition: transform 0.2s cubic-bezier(0.22, 1, 0.36, 1), border-color 0.2s ease, box-shadow 0.2s ease;
}

.kpi-card:hover {
  transform: translateY(-2px);
  border-color: #0f4c3a !important;
  box-shadow: 0 8px 18px rgba(15, 76, 58, 0.08);
}

.stat-tile,
.stat-tile-light {
  transition: transform 0.2s cubic-bezier(0.22, 1, 0.36, 1);
}

.stat-tile:hover,
.stat-tile-light:hover {
  transform: translateY(-2px);
}

.live-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background-color: #ffc107;
  display: inline-block;
  animation: livePulse 1.8s ease-in-out infinite;
}

@keyframes livePulse {
  0%, 100% {
    opacity: 1;
    transform: scale(1);
    box-shadow: 0 0 0 0 rgba(255, 193, 7, 0.55);
  }
  50% {
    opacity: 0.7;
    transform: scale(1.18);
    box-shadow: 0 0 0 5px rgba(255, 193, 7, 0);
  }
}

.peak-bar {
  transition: height 0.55s cubic-bezier(0.22, 1, 0.36, 1), transform 0.16s ease, opacity 0.25s ease;
  cursor: pointer;
}

.peak-bar:hover {
  transform: scaleY(1.06);
  filter: brightness(1.08);
}

.daily-chart-container {
  position: relative;
  width: 100%;
  height: 180px;
  cursor: crosshair;
  user-select: none;
  touch-action: pan-y;
}

.daily-chart-svg {
  width: 100%;
  height: 180px;
  display: block;
}

.daily-chart-tooltip {
  position: absolute;
  top: 6px;
  z-index: 5;
  min-width: 175px;
  padding: 8px 12px;
  border-radius: 12px;
  border: 1px solid rgba(128, 128, 128, 0.2);
  pointer-events: none;
  white-space: nowrap;
}

.pulse-ring {
  animation: pulseDot 1.4s ease-out infinite;
}

.tooltip-pop-enter-active,
.tooltip-pop-leave-active {
  transition: opacity 0.16s ease, top 0.16s ease;
}

.tooltip-pop-enter,
.tooltip-pop-leave-to {
  opacity: 0;
  top: 12px;
}

@keyframes pulseDot {
  0% {
    r: 6;
    fill-opacity: 0.35;
  }
  100% {
    r: 14;
    fill-opacity: 0;
  }
}

.product-row {
  transition: background-color 0.18s ease, transform 0.18s ease;
}

.product-row:hover {
  transform: translateX(3px);
}

.spin-refresh {
  animation: spin 0.9s linear infinite;
}

@keyframes spin {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.slide-fade-enter-active,
.slide-fade-leave-active {
  transition: all 0.22s ease;
}

.slide-fade-enter,
.slide-fade-leave-to {
  opacity: 0;
  transform: translateY(-5px);
}

.fade-fast-enter-active,
.fade-fast-leave-active {
  transition: opacity 0.2s ease;
}

.fade-fast-enter,
.fade-fast-leave-to {
  opacity: 0;
}

@media (prefers-reduced-motion: reduce) {
  .anim-fade-down,
  .anim-fade-up,
  .anim-stagger,
  .live-dot,
  .spin-refresh,
  .pulse-ring {
    animation: none !important;
  }
  .kpi-card,
  .stat-tile,
  .stat-tile-light,
  .peak-bar,
  .product-row {
    transition: none !important;
  }
}
</style>
