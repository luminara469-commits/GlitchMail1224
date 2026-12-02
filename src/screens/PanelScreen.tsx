import React, { useRef, useState } from 'react';
import { Copy, FileDown, ShieldCheck } from 'lucide-react';
import {
  ChoiceChip,
  EmptyState,
  GButton,
  GCard,
  GField,
  Hero,
  Notice,
  SectionTitle,
  SkeletonList,
  SubScaffold,
} from '../components/Ui';
import { useApp } from '../context/AppContext';
import { faIcon, panelTone } from '../theme';

export const PanelScreen: React.FC<{ onBack: () => void }> = ({ onBack }) => {
  const vm = useApp();
  const top = vm.panelStack[vm.panelStack.length - 1];
  const storeKey = top ? vm.panelStore(top) : '';
  const d = storeKey ? vm.data[storeKey] : undefined;
  const err = storeKey ? vm.panelErr[storeKey] : undefined;

  const [formVals, setFormVals] = useState<Record<string, string>>({});
  const [decryptPw, setDecryptPw] = useState('');
  const fileRef = useRef<HTMLInputElement | null>(null);

  const title = d?.title ? String(d.title) : top?.key ?? 'Panel';
  const blocks: Record<string, any>[] = Array.isArray(d?.blocks) ? d.blocks : [];

  return (
    <SubScaffold title={title} onBack={onBack}>
      <input
        ref={fileRef}
        type="file"
        accept=".gmb,application/octet-stream"
        className="hidden"
        onChange={(e) => {
          const f = e.target.files?.[0];
          e.target.value = '';
          if (f) void vm.panelDecrypt(f, decryptPw);
        }}
      />

      {err ? (
        <Notice text={err} tone="rose" />
      ) : !d ? (
        <SkeletonList count={4} height={90} />
      ) : (
        blocks.map((b, idx) => {
          const type = String(b.type ?? '');
          if (type === 'hero') {
            return (
              <GCard key={idx} riseIndex={idx}>
                <Hero
                  icon={faIcon(String(b.icon ?? 'shield'))}
                  title={String(b.title ?? title)}
                  sub={b.sub ? String(b.sub) : undefined}
                  tone={panelTone(String(b.tone ?? 'blue'))}
                />
              </GCard>
            );
          }
          if (type === 'notice') {
            return <Notice key={idx} text={String(b.text ?? '')} tone={panelTone(String(b.tone ?? 'blue'))} />;
          }
          if (type === 'empty') {
            return (
              <GCard key={idx}>
                <EmptyState icon={faIcon(String(b.icon ?? 'inbox'))} text={String(b.text ?? 'Kosong.')} />
              </GCard>
            );
          }
          if (type === 'stats') {
            const items: Record<string, any>[] = Array.isArray(b.items) ? b.items : [];
            return (
              <div key={idx} className="grid grid-cols-2 gap-3">
                {items.map((it, i) => (
                  <GCard key={i} riseIndex={i}>
                    <p className="text-xs text-[var(--gm-mute)]">{String(it.label ?? '')}</p>
                    <p className="text-lg font-extrabold text-[var(--gm-ink)] mt-1">{String(it.value ?? '')}</p>
                  </GCard>
                ))}
              </div>
            );
          }
          if (type === 'actions') {
            const items: Record<string, any>[] = Array.isArray(b.items) ? b.items : [];
            return (
              <GCard key={idx}>
                <div className="flex flex-wrap gap-2">
                  {items.map((a, i) => (
                    <ChoiceChip
                      key={i}
                      text={String(a.label ?? '')}
                      selected={Boolean(a.active)}
                      onClick={() => {
                        if (!top) return;
                        if (a.panel) vm.openPanel(String(a.panel), a.query ? String(a.query) : '');
                        else if (a.query !== undefined) vm.panelNavigate(String(a.query));
                        else if (a.dl) void vm.panelDownload(top, String(a.dl), {});
                        else if (a.do) void vm.panelAct(top, String(a.do), (a.body as Record<string, any>) ?? {});
                      }}
                    />
                  ))}
                </div>
              </GCard>
            );
          }
          if (type === 'list') {
            const items: Record<string, any>[] = Array.isArray(b.items) ? b.items : [];
            return (
              <div key={idx} className="flex flex-col gap-2.5">
                {b.title && <SectionTitle text={String(b.title)} />}
                {items.map((it, i) => (
                  <GCard key={i} riseIndex={i}>
                    <div className="flex items-start justify-between gap-2">
                      <div className="min-w-0">
                        <p className="font-bold text-sm text-[var(--gm-ink)] break-all">{String(it.title ?? '')}</p>
                        {it.sub && <p className="text-xs text-[var(--gm-mute)] mt-0.5">{String(it.sub)}</p>}
                      </div>
                      {it.copy && (
                        <button
                          type="button"
                          onClick={() => {
                            void navigator.clipboard?.writeText(String(it.copy));
                            vm.showToast('Disalin.');
                          }}
                          className="p-2 rounded-xl bg-[var(--gm-bg)] text-[var(--gm-brand)] cursor-pointer"
                        >
                          <Copy className="w-4 h-4" />
                        </button>
                      )}
                    </div>
                  </GCard>
                ))}
              </div>
            );
          }
          if (type === 'form') {
            const fields: Record<string, any>[] = Array.isArray(b.fields) ? b.fields : [];
            const isDecrypt = String(b.do ?? '') === 'backup_decrypt';
            return (
              <GCard key={idx}>
                <div className="flex flex-col gap-3">
                  {b.title && <SectionTitle text={String(b.title)} />}
                  {isDecrypt ? (
                    <>
                      <GField value={decryptPw} onChange={setDecryptPw} label="Password backup (.gmb)" type="password" />
                      <GButton disabled={vm.busy} onClick={() => fileRef.current?.click()}>
                        <FileDown className="w-4 h-4" />
                        <span>Pilih File .gmb & Dekripsi</span>
                      </GButton>
                    </>
                  ) : (
                    <>
                      {fields.map((f, i) => {
                        const name = String(f.name ?? `f_${i}`);
                        const val = formVals[name] ?? String(f.value ?? '');
                        return (
                          <GField
                            key={name}
                            value={val}
                            onChange={(v) => setFormVals((prev) => ({ ...prev, [name]: v }))}
                            label={String(f.label ?? name)}
                            multiline={String(f.type ?? '') === 'textarea'}
                          />
                        );
                      })}
                      <GButton
                        disabled={vm.busy}
                        onClick={() => {
                          if (!top) return;
                          const body: Record<string, any> = {};
                          for (const f of fields) {
                            const name = String(f.name ?? '');
                            if (name) body[name] = formVals[name] ?? String(f.value ?? '');
                          }
                          void vm.panelAct(top, String(b.do ?? 'save'), body);
                        }}
                      >
                        <ShieldCheck className="w-4 h-4" />
                        <span>{String(b.submit ?? 'Simpan')}</span>
                      </GButton>
                    </>
                  )}
                </div>
              </GCard>
            );
          }
          return (
            <GCard key={idx}>
              <p className="text-xs text-[var(--gm-ink2)]">{String(b.text ?? b.title ?? '')}</p>
            </GCard>
          );
        })
      )}
    </SubScaffold>
  );
};
