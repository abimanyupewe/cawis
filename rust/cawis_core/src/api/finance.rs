#[flutter_rust_bridge::frb(sync)]
pub fn account_balance(
    account_id: String,
    initial_balance: i64,
    transaction_account_ids: Vec<String>,
    transaction_amounts: Vec<i64>,
    transaction_types: Vec<String>,
    transaction_deleted: Vec<bool>,
    transfer_sources: Vec<String>,
    transfer_destinations: Vec<String>,
    transfer_amounts: Vec<i64>,
    transfer_deleted: Vec<bool>,
) -> Result<i64, String> {
    let transaction_len = transaction_account_ids.len();
    if [
        transaction_amounts.len(),
        transaction_types.len(),
        transaction_deleted.len(),
    ]
    .iter()
    .any(|length| *length != transaction_len)
    {
        return Err("Transaction input lengths do not match.".into());
    }

    let transfer_len = transfer_sources.len();
    if [
        transfer_destinations.len(),
        transfer_amounts.len(),
        transfer_deleted.len(),
    ]
    .iter()
    .any(|length| *length != transfer_len)
    {
        return Err("Transfer input lengths do not match.".into());
    }

    let mut balance = initial_balance;
    for index in 0..transaction_len {
        if transaction_deleted[index] || transaction_account_ids[index] != account_id {
            continue;
        }
        let amount = transaction_amounts[index];
        if amount <= 0 {
            return Err("Transaction amount must be positive.".into());
        }
        balance = match transaction_types[index].as_str() {
            "INCOME" => balance.checked_add(amount),
            "EXPENSE" => balance.checked_sub(amount),
            _ => return Err("Unsupported transaction type.".into()),
        }
        .ok_or_else(|| "Account balance exceeds supported range.".to_string())?;
    }

    for index in 0..transfer_len {
        if transfer_deleted[index] {
            continue;
        }
        let amount = transfer_amounts[index];
        if amount <= 0 {
            return Err("Transfer amount must be positive.".into());
        }
        if transfer_sources[index] == account_id {
            balance = balance
                .checked_sub(amount)
                .ok_or_else(|| "Account balance exceeds supported range.".to_string())?;
        }
        if transfer_destinations[index] == account_id {
            balance = balance
                .checked_add(amount)
                .ok_or_else(|| "Account balance exceeds supported range.".to_string())?;
        }
    }

    Ok(balance)
}

#[flutter_rust_bridge::frb(sync)]
pub fn pocket_balance(types: Vec<String>, amounts: Vec<i64>) -> Result<i64, String> {
    if types.len() != amounts.len() {
        return Err("Pocket input lengths do not match.".into());
    }
    types
        .iter()
        .zip(amounts)
        .try_fold(0_i64, |balance, (kind, amount)| {
            if amount <= 0 {
                return Err("Pocket amount must be positive.".into());
            }
            let delta = match kind.as_str() {
                "ALLOCATE" | "MOVE_IN" => amount,
                "WITHDRAW" | "MOVE_OUT" => -amount,
                _ => return Err("Unsupported pocket transaction type.".into()),
            };
            balance
                .checked_add(delta)
                .ok_or_else(|| "Pocket balance exceeds supported range.".to_string())
        })
}

#[flutter_rust_bridge::frb(sync)]
pub fn budget_spent(
    category_id: String,
    start_micros: i64,
    end_micros: i64,
    transaction_category_ids: Vec<Option<String>>,
    transaction_types: Vec<String>,
    transaction_amounts: Vec<i64>,
    transaction_dates_micros: Vec<i64>,
    transaction_deleted: Vec<bool>,
) -> Result<i64, String> {
    let len = transaction_category_ids.len();
    if [
        transaction_types.len(),
        transaction_amounts.len(),
        transaction_dates_micros.len(),
        transaction_deleted.len(),
    ]
    .iter()
    .any(|item_len| *item_len != len)
    {
        return Err("Budget input lengths do not match.".into());
    }

    (0..len).try_fold(0_i64, |spent, index| {
        let amount = transaction_amounts[index];
        if transaction_deleted[index]
            || transaction_types[index] != "EXPENSE"
            || transaction_category_ids[index].as_deref() != Some(&category_id)
            || transaction_dates_micros[index] < start_micros
            || transaction_dates_micros[index] > end_micros
        {
            return Ok(spent);
        }
        if amount <= 0 {
            return Err("Transaction amount must be positive.".into());
        }
        spent
            .checked_add(amount)
            .ok_or_else(|| "Budget spent amount exceeds supported range.".to_string())
    })
}

#[flutter_rust_bridge::frb(sync)]
pub fn total_assets(
    active_account_ids: Vec<String>,
    balance_account_ids: Vec<String>,
    balances: Vec<i64>,
) -> Result<i64, String> {
    if balance_account_ids.len() != balances.len() {
        return Err("Balance input lengths do not match.".into());
    }
    balance_account_ids
        .iter()
        .zip(balances)
        .filter(|(account_id, _)| active_account_ids.contains(account_id))
        .try_fold(0_i64, |total, (_, balance)| {
            total
                .checked_add(balance)
                .ok_or_else(|| "Total assets exceed supported range.".to_string())
        })
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_amount_positive(amount: i64) -> Option<String> {
    (amount <= 0).then(|| "must be greater than zero".to_string())
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_non_negative(amount: i64) -> Option<String> {
    (amount < 0).then(|| "must not be negative".to_string())
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_transfer(
    source_account_id: String,
    destination_account_id: String,
    amount: i64,
) -> Option<String> {
    if source_account_id == destination_account_id {
        Some("source and destination accounts must differ".to_string())
    } else {
        validate_amount_positive(amount)
    }
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_pocket_withdraw(amount: i64, current_balance: i64) -> Option<String> {
    if let Some(error) = validate_amount_positive(amount) {
        return Some(error);
    }
    (amount > current_balance).then(|| format!("exceeds pocket balance ({current_balance})"))
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_budget(amount: i64, start_micros: i64, end_micros: i64) -> Option<String> {
    if let Some(error) = validate_amount_positive(amount) {
        return Some(error);
    }
    (end_micros < start_micros).then(|| "endDate must not be before startDate".to_string())
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_goal_target(target_amount: i64) -> Option<String> {
    validate_amount_positive(target_amount)
}

#[flutter_rust_bridge::frb(sync)]
pub fn validate_transaction_refs(
    account_exists: bool,
    account_deleted: bool,
    account_archived: bool,
    category_id: Option<String>,
    category_exists: bool,
    category_deleted: bool,
    category_type: Option<String>,
    transaction_type: String,
) -> Option<String> {
    if !account_exists || account_deleted {
        return Some("account not found".into());
    }
    if account_archived {
        return Some("account is archived".into());
    }
    if category_id.is_some()
        && (!category_exists
            || category_deleted
            || category_type.as_deref() != Some(&transaction_type))
    {
        return Some("category must match transaction type".into());
    }
    None
}

#[flutter_rust_bridge::frb(sync)]
pub fn normalize_optional_text(value: Option<String>) -> Option<String> {
    value.and_then(|text| {
        let text = text.trim();
        (!text.is_empty()).then(|| text.to_string())
    })
}

#[flutter_rust_bridge::frb(sync)]
pub fn normalize_required_text(value: String) -> Option<String> {
    let text = value.trim();
    (!text.is_empty()).then(|| text.to_string())
}
