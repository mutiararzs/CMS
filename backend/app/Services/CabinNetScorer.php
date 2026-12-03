<?php

namespace App\Services;

class CabinNetScorer
{
    /**
     * @param  int[]  $answers  60 jawaban (1-5), urut sesuai nomor item 1-60
     */
    public function score(array $answers): array
    {
        $domainNames = config('cabinnet.domains');
        $interests = config('cabinnet.basic_interests');

        $basic = [];
        $domainRaw = array_fill_keys(array_keys($domainNames), 0);
        $domainN = array_fill_keys(array_keys($domainNames), 0);

        // Skor mentah minat dasar (3 item berurutan), lalu skor mentah domain
        foreach ($interests as $i => $b) {
            $raw = $answers[$i * 3] + $answers[$i * 3 + 1] + $answers[$i * 3 + 2];
            $basic[] = $b + ['order' => $i, 'raw' => $raw];
            $domainRaw[$b['domain']] += $raw;
            $domainN[$b['domain']] += 3;
        }

        // Persen domain = (raw - n) / (4n) * 100.
        // units = nilai yang sama dalam bilangan bulat (skala 0-144),
        // supaya perbandingan seri tidak terganggu pembulatan desimal.
        $domains = [];
        $order = 0;
        foreach ($domainNames as $code => $name) {
            $n = $domainN[$code];
            $domains[] = [
                'code'  => $code,
                'name'  => $name,
                'raw'   => $domainRaw[$code],
                'units' => intdiv(36, $n) * ($domainRaw[$code] - $n),
                'order' => $order++,
            ];
        }

        // Peringkat domain: persen terbesar; seri mengikuti urutan R-I-A-S-E-C
        usort($domains, fn ($a, $b) =>
            [$b['units'], $a['order']] <=> [$a['units'], $b['order']]);
        $domainUnits = array_column($domains, 'units', 'code');

        // Peringkat minat dasar. Seri: persen domain lebih besar didahulukan,
        // lalu urutan Tabel Item (yang tersusun per domain R-I-A-S-E-C).
        usort($basic, fn ($a, $b) =>
            [$b['raw'], $domainUnits[$b['domain']], $a['order']]
            <=> [$a['raw'], $domainUnits[$a['domain']], $b['order']]);

        return [
            'holland_code' => implode('-', array_column(array_slice($domains, 0, 3), 'code')),

            'domains' => array_map(fn ($d, $i) => [
                'rank'    => $i + 1,
                'code'    => $d['code'],
                'name'    => $d['name'],
                'raw'     => $d['raw'],
                'percent' => round($d['units'] / 144 * 100, 1),
            ], $domains, array_keys($domains)),

            'basic_interests' => array_map(fn ($b, $i) => [
                'rank'    => $i + 1,
                'code'    => $b['code'],
                'name'    => $b['name'],
                'domain'  => $b['domain'],
                'raw'     => $b['raw'],
                'percent' => round(($b['raw'] - 3) / 12 * 100, 1),
            ], $basic, array_keys($basic)),
        ];
    }
}