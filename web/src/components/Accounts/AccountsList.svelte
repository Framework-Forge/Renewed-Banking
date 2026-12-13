<script lang="ts">
    import { accounts, activeAccount, translations } from "../../store/stores";
    import { fetchNui } from "../../utils/fetchNui";
    import AccountListItem from "./AccountListItem.svelte";
    let accSearch = "";
    let operation: 'create' | 'rename' | 'delete' | null = null;
    let target = '';
    let name = '';
    let saving = false;
    let message = '';
    const text = (key: string, fallback = key) => $translations?.[key] ?? fallback;
    $: selected = $accounts.find(account => account.id === $activeAccount);
    $: canManage = selected?.owner && selected.creator === $accounts[0]?.id;

    function choose(action: 'create' | 'rename' | 'delete') {
        operation = action;
        target = selected?.id ?? '';
        name = action === 'rename' ? target : '';
        message = '';
    }

    async function submit() {
        if (!operation || saving) return;
        const action = operation;
        const normalized = name.trim().toLowerCase();
        if (action !== 'delete' && !/^[a-z0-9_-]{1,50}$/.test(normalized)) {
            message = text('account_id_invalid', 'Use up to 50 letters, numbers, hyphens or underscores.');
            return;
        }
        const endpoint = { create: 'createBankAccount', rename: 'renameBankAccount', delete: 'deleteBankAccount' }[action];
        saving = true;
        message = '';
        try {
            const result = await fetchNui(endpoint, { account: target, name: normalized });
            if (!result?.success) {
                message = text('account_update_failed', 'Could not update the account.');
                return;
            }
            if (Array.isArray(result.accounts) && result.accounts.length) {
                const next = action === 'delete' ? result.accounts[0].id : normalized;
                accounts.set(result.accounts);
                activeAccount.set(result.accounts.some((account: any) => account.id === next) ? next : result.accounts[0].id);
            }
            operation = null;
            message = text('account_update_success', 'Account updated.');
        } catch {
            message = text('account_update_failed', 'Could not update the account.');
        } finally {
            saving = false;
        }
    }
</script>

<section class="accounts-list-container">
    <div class="list-header">
        <h3 class="heading">{$translations.accounts}</h3>
        <div class="account-tools">
            <button type="button" on:click={() => choose('create')} disabled={saving}>{text('create_account')}</button>
            {#if canManage}
                <button type="button" on:click={() => choose('rename')} disabled={saving}>{text('edit_acc_name')}</button>
                <button type="button" on:click={() => choose('delete')} disabled={saving || Number(selected.amount) !== 0}
                    title={text('account_delete_empty', 'Only accounts with a zero balance can be closed.')}>{text('delete_account')}</button>
            {/if}
        </div>
        {#if operation}
            <form class="account-form" on:submit|preventDefault={submit}>
                {#if operation === 'delete'}
                    <p>{text('account_delete_confirm', 'Close this account and remove its members?')} <strong>#{target}</strong></p>
                {:else}
                    <label for="bank-account-id">{text('account_id')}</label>
                    <input id="bank-account-id" maxlength="50" required bind:value={name} disabled={saving} />
                {/if}
                <div class="account-tools">
                    <button type="submit" disabled={saving}>{text('confirm')}</button>
                    <button type="button" on:click={() => operation = null} disabled={saving}>{text('cancel')}</button>
                </div>
            </form>
        {/if}
        {#if message}<p class="account-feedback" role="status">{message}</p>{/if}
        <div class="search-box">
            <i class="fa-solid fa-magnifying-glass"></i>
            <input type="text" class="acc-search" placeholder={$translations.account_search} bind:value={accSearch} />
        </div>
    </div>
    
    <div class="scroller">
        {#if $accounts.filter(item => item.name.toLowerCase().includes(accSearch.toLowerCase())).length > 0}
            <div class="cards-grid">
                {#each $accounts.filter(item => item.name.toLowerCase().includes(accSearch.toLowerCase())) as account (account.id)}
                    <AccountListItem {account} />
                {/each}
            </div>
        {:else}
            <div class="empty-state">
                <i class="fa-solid fa-circle-exclamation"></i>
                <h3>{$translations.account_not_found}</h3>
            </div>
        {/if}
    </div>
</section>

<style>
    .accounts-list-container {
        flex: 0 0 380px;
        display: flex;
        flex-direction: column;
        height: 100%;
    }

    .list-header {
        margin-bottom: 2rem;
    }

    .heading {
        font-size: 1.25rem;
        font-weight: 700;
        color: var(--clr-text-bright);
        margin-bottom: 1.25rem;
    }

    .account-tools{display:flex;flex-wrap:wrap;gap:.4rem;margin-bottom:.65rem}
    .account-tools button,.account-form input{background:var(--clr-primary);color:var(--clr-text-bright);border:1px solid var(--clr-border);border-radius:7px;padding:.5rem .65rem}
    .account-tools button{cursor:pointer}.account-tools button:hover:not(:disabled){border-color:var(--clr-green)}
    .account-tools button:disabled{opacity:.45;cursor:default}
    .account-form{display:grid;gap:.5rem;margin-bottom:.65rem}.account-form p,.account-feedback{margin:.3rem 0 .65rem}
    .account-feedback{font-size:.85rem;color:var(--clr-text-muted)}

    .search-box {
        position: relative;
        width: 100%;
    }

    .search-box i {
        position: absolute;
        left: 1.25rem;
        top: 50%;
        transform: translateY(-50%);
        color: var(--clr-text-muted);
        font-size: 0.9rem;
    }

    .acc-search {
        width: 100%;
        border-radius: 12px;
        border: 1px solid var(--clr-border);
        padding: 1rem 1rem 1rem 3rem;
        background-color: var(--clr-primary);
        color: var(--clr-text-bright);
        font-size: 0.95rem;
        transition: all 0.2s ease;
    }

    .acc-search:focus {
        border-color: var(--clr-green);
        background: var(--clr-primary-light);
    }

    .scroller {
        flex: 1;
        overflow-y: auto;
        padding-right: 0.5rem;
    }

    .cards-grid {
        display: flex;
        flex-direction: column;
        gap: 1.25rem;
    }

    .empty-state {
        display: flex;
        flex-direction: column;
        align-items: center;
        justify-content: center;
        padding: 3rem 1rem;
        color: var(--clr-text-muted);
        text-align: center;
        background: var(--clr-primary);
        border-radius: 16px;
        border: 1px dashed var(--clr-border);
    }

    .empty-state i {
        font-size: 2.5rem;
        margin-bottom: 1rem;
        opacity: 0.5;
    }

    .empty-state h3 {
        font-size: 1rem;
        font-weight: 500;
        margin: 0;
    }
</style>
