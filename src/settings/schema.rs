use std::collections::HashSet;
use std::fmt;

use serde::{Deserialize, Serialize};
use serde_json::Value;

use crate::cli::ProviderId;

const SCHEMA_VERSION: u32 = 1;
const MIN_REFRESH: u32 = 30;
const MAX_REFRESH: u32 = 3600;
const LEGACY_REMINDER_MINUTES: std::ops::RangeInclusive<u64> = 15..=1440;

#[derive(Debug, Clone, Copy, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum DisplayMetric {
    Used,
    Remaining,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct ProviderSetting {
    pub id: ProviderIdJson,
    pub enabled: bool,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq, Hash)]
pub struct ProviderIdJson(pub ProviderId);

impl Serialize for ProviderIdJson {
    fn serialize<S>(&self, serializer: S) -> Result<S::Ok, S::Error>
    where
        S: serde::Serializer,
    {
        serializer.serialize_str(self.0.as_str())
    }
}

impl<'de> Deserialize<'de> for ProviderIdJson {
    fn deserialize<D>(deserializer: D) -> Result<Self, D::Error>
    where
        D: serde::Deserializer<'de>,
    {
        let raw = String::deserialize(deserializer)?;
        ProviderId::parse_word(&raw)
            .map(ProviderIdJson)
            .ok_or_else(|| serde::de::Error::custom(format!("unknown provider id '{raw}'")))
    }
}

fn default_show_window() -> bool {
    true
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct DisplaySettings {
    pub metric: DisplayMetric,
    #[serde(default = "default_show_window")]
    pub show_weekly: bool,
    #[serde(default = "default_show_window")]
    pub show_session: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct NotificationSettings {
    pub enabled: bool,
}

#[derive(Debug, Clone, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", deny_unknown_fields)]
pub struct Settings {
    pub schema_version: u32,
    pub providers: Vec<ProviderSetting>,
    pub display: DisplaySettings,
    pub refresh_interval_seconds: u32,
    pub notifications: NotificationSettings,
}

/// Settings validation / parse error (maps to helper exit code 3).
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SettingsError {
    message: String,
}

impl SettingsError {
    pub fn new(message: impl Into<String>) -> Self {
        Self {
            message: message.into(),
        }
    }

    pub fn message(&self) -> &str {
        &self.message
    }
}

impl fmt::Display for SettingsError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for SettingsError {}

/// Whether a provider is on by default in a freshly written document.
pub fn default_enabled(id: ProviderId) -> bool {
    match id {
        ProviderId::Claude | ProviderId::Codex => true,
        ProviderId::Grok | ProviderId::Antigravity => false,
    }
}

/// What a parse does when the document omits a catalog provider.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum MissingProviders {
    /// SET-006: an incomplete `providers` array is a validation error. This is
    /// the policy for `config apply`, which writes a complete document and so
    /// must be handed one.
    Reject,
    /// Fill the missing IDs from the catalog with [`default_enabled`] so a
    /// document written before a catalog addition still parses. Reads use this
    /// in memory and leave the file alone (SET-007); the migration uses the
    /// returned "injected" flag to know it must rewrite the file.
    FillFromCatalog,
}

/// The provider IDs every v10 document has carried since v10 shipped (SET-024,
/// MIG-009A). A file listing all of them may be completed from the catalog;
/// anything less is not a v10 document we may repair.
///
/// `Amp` was retired 2026-09-17 and dropped from this list; a document that
/// still carries a legacy `amp` provider entry has that entry discarded by
/// [`strip_legacy_amp_provider_entries`] before this check ever sees it, so
/// dropping it here does not regress completion for such a file.
pub const ORIGINAL_V10_PROVIDERS: &[ProviderId] =
    &[ProviderId::Claude, ProviderId::Codex, ProviderId::Grok];

fn carries_original_v10_providers(providers: &[ProviderSetting]) -> bool {
    ORIGINAL_V10_PROVIDERS
        .iter()
        .all(|id| providers.iter().any(|p| p.id.0 == *id))
}

impl Settings {
    /// Product defaults (missing file returns these without creating a file).
    pub fn defaults() -> Self {
        Self {
            schema_version: SCHEMA_VERSION,
            providers: ProviderId::ALL
                .into_iter()
                .map(|id| ProviderSetting {
                    id: ProviderIdJson(id),
                    enabled: default_enabled(id),
                })
                .collect(),
            display: DisplaySettings {
                metric: DisplayMetric::Remaining,
                show_weekly: true,
                show_session: true,
            },
            refresh_interval_seconds: 60,
            notifications: NotificationSettings { enabled: true },
        }
    }

    /// Parse a complete document from JSON bytes without discarding unknown keys.
    pub fn parse_strict(raw: &[u8]) -> Result<Self, SettingsError> {
        let (settings, _) = Self::parse_with_policy(raw, MissingProviders::Reject)?;
        Ok(settings)
    }

    /// Parse a document under an explicit [`MissingProviders`] policy.
    ///
    /// Returns the validated document plus whether providers were injected
    /// (always `false` under [`MissingProviders::Reject`]).
    pub fn parse_with_policy(
        raw: &[u8],
        policy: MissingProviders,
    ) -> Result<(Self, bool), SettingsError> {
        let mut value: Value = serde_json::from_slice(raw)
            .map_err(|err| SettingsError::new(format!("invalid settings JSON: {err}")))?;
        validate_legacy_updates_block(&value)?;
        if let Some(obj) = value.as_object_mut() {
            obj.remove("updates");
        }
        strip_legacy_reminder_minutes(&mut value)?;
        strip_legacy_amp_provider_entries(&mut value);
        let mut settings: Self = serde_json::from_value(value)
            .map_err(|err| SettingsError::new(format!("invalid settings document: {err}")))?;

        let mut injected = false;
        if policy == MissingProviders::FillFromCatalog
            && carries_original_v10_providers(&settings.providers)
        {
            for id in ProviderId::ALL {
                if !settings.providers.iter().any(|p| p.id.0 == id) {
                    settings.providers.push(ProviderSetting {
                        id: ProviderIdJson(id),
                        enabled: default_enabled(id),
                    });
                    injected = true;
                }
            }
        }

        settings.validate()?;
        Ok((settings, injected))
    }

    /// Semantic validation beyond `deny_unknown_fields`.
    pub fn validate(&self) -> Result<(), SettingsError> {
        if self.schema_version != SCHEMA_VERSION {
            return Err(SettingsError::new(format!(
                "schemaVersion must be {SCHEMA_VERSION}"
            )));
        }
        if !(MIN_REFRESH..=MAX_REFRESH).contains(&self.refresh_interval_seconds) {
            return Err(SettingsError::new(format!(
                "refreshIntervalSeconds must be in {MIN_REFRESH}..={MAX_REFRESH}"
            )));
        }
        let mut seen = HashSet::new();
        for item in &self.providers {
            if !seen.insert(item.id.0) {
                return Err(SettingsError::new(format!(
                    "duplicate provider id '{}'",
                    item.id.0
                )));
            }
        }
        for required in ProviderId::ALL {
            if !seen.contains(&required) {
                return Err(SettingsError::new(format!(
                    "missing provider id '{}'",
                    required.as_str()
                )));
            }
        }
        if self.providers.len() != ProviderId::ALL.len() {
            return Err(SettingsError::new(
                "providers must list every supported provider exactly once",
            ));
        }
        Ok(())
    }

    /// Canonical JSON object plus trailing newline.
    pub fn to_canonical_json_line(&self) -> Result<String, SettingsError> {
        self.validate()?;
        let mut body = serde_json::to_string(self)
            .map_err(|err| SettingsError::new(format!("settings serialization failed: {err}")))?;
        body.push('\n');
        Ok(body)
    }
}

/// Discard a legacy `{"id":"amp","enabled":<bool>}` provider entry (Amp was
/// retired 2026-09-17). Only that exact two-key shape is tolerated; anything
/// else naming id `"amp"` (an extra field, a non-boolean `enabled`) is left in
/// place so the normal unknown-provider or unknown-field error fires below,
/// the same way any other malformed entry does.
fn strip_legacy_amp_provider_entries(value: &mut Value) {
    let Some(array) = value
        .as_object_mut()
        .and_then(|obj| obj.get_mut("providers"))
        .and_then(Value::as_array_mut)
    else {
        return;
    };
    array.retain(|entry| {
        let Some(obj) = entry.as_object() else {
            return true;
        };
        let is_amp = obj.get("id").and_then(Value::as_str) == Some("amp");
        let exact_legacy_shape =
            obj.len() == 2 && obj.get("enabled").is_some_and(Value::is_boolean);
        !(is_amp && exact_legacy_shape)
    });
}

fn validate_legacy_updates_block(value: &Value) -> Result<(), SettingsError> {
    // Legacy block written by 10.3.24 through 10.5.1: `Settings` has no
    // `updates` field, so it must be validated and stripped here before
    // `deny_unknown_fields` gets a chance to reject the whole document.
    let Some(updates) = value.get("updates") else {
        return Ok(());
    };
    let updates = updates
        .as_object()
        .ok_or_else(|| SettingsError::new("updates must be an object"))?;
    for (key, val) in updates {
        if key != "automatic" {
            return Err(SettingsError::new(format!("unknown updates key '{key}'")));
        }
        if !val.is_boolean() {
            return Err(SettingsError::new("updates.automatic must be a boolean"));
        }
    }
    if !updates.contains_key("automatic") {
        return Err(SettingsError::new("updates.automatic is required"));
    }
    Ok(())
}

/// `notifications.reminderMinutes` (written through 11.0.2) set how often an
/// alert repeated. Alerts no longer repeat, so a stored value still reads,
/// within the range those releases accepted, and the next write drops it.
fn strip_legacy_reminder_minutes(value: &mut Value) -> Result<(), SettingsError> {
    let Some(notifications) = value
        .get_mut("notifications")
        .and_then(Value::as_object_mut)
    else {
        return Ok(());
    };
    let Some(minutes) = notifications.remove("reminderMinutes") else {
        return Ok(());
    };
    match minutes.as_u64() {
        Some(n) if LEGACY_REMINDER_MINUTES.contains(&n) => Ok(()),
        _ => Err(SettingsError::new(format!(
            "reminderMinutes must be an integer in {}..={}",
            LEGACY_REMINDER_MINUTES.start(),
            LEGACY_REMINDER_MINUTES.end()
        ))),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn defaults_validate_and_round_trip() {
        let defaults = Settings::defaults();
        defaults.validate().unwrap();
        let line = defaults.to_canonical_json_line().unwrap();
        let parsed = Settings::parse_strict(line.as_bytes()).unwrap();
        assert_eq!(parsed, defaults);
    }

    #[test]
    fn rejects_unknown_keys_and_duplicate_providers() {
        let unknown = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"theme":"dark"}"#;
        assert!(Settings::parse_strict(unknown)
            .unwrap_err()
            .message()
            .contains("unknown"));

        let dup = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"claude","enabled":false},{"id":"amp","enabled":true},{"id":"grok","enabled":true}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        assert!(Settings::parse_strict(dup).is_err());
    }

    #[test]
    fn missing_provider_is_rejected_only_under_the_strict_policy() {
        let four = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        let err = Settings::parse_strict(four).unwrap_err();
        assert!(err.message().contains("antigravity"), "{}", err.message());

        let (repaired, injected) =
            Settings::parse_with_policy(four, MissingProviders::FillFromCatalog).unwrap();
        assert!(injected);
        assert_eq!(repaired.providers.len(), ProviderId::ALL.len());
        let antigravity = repaired
            .providers
            .iter()
            .find(|p| p.id.0 == ProviderId::Antigravity)
            .expect("antigravity injected");
        assert!(!antigravity.enabled);

        let complete = Settings::defaults().to_canonical_json_line().unwrap();
        let (parsed, injected) =
            Settings::parse_with_policy(complete.as_bytes(), MissingProviders::FillFromCatalog)
                .unwrap();
        assert!(!injected);
        assert_eq!(parsed, Settings::defaults());
    }

    #[test]
    fn filled_rows_come_from_default_enabled_not_a_hard_coded_false() {
        let four = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        let (filled, injected) =
            Settings::parse_with_policy(four, MissingProviders::FillFromCatalog).unwrap();
        assert!(injected);
        for id in [ProviderId::Claude, ProviderId::Codex, ProviderId::Grok] {
            let row = filled.providers.iter().find(|p| p.id.0 == id).unwrap();
            assert!(row.enabled, "{id} was written enabled and must stay so");
        }
        let injected_row = filled
            .providers
            .iter()
            .find(|p| p.id.0 == ProviderId::Antigravity)
            .expect("antigravity injected");
        assert_eq!(
            injected_row.enabled,
            default_enabled(ProviderId::Antigravity)
        );
    }

    #[test]
    fn fill_from_catalog_never_repairs_a_truncated_document() {
        let truncated = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        let err =
            Settings::parse_with_policy(truncated, MissingProviders::FillFromCatalog).unwrap_err();
        assert!(
            err.message().contains("missing provider id"),
            "{}",
            err.message()
        );
        let empty = br#"{"schemaVersion":1,"providers":[],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        assert!(Settings::parse_with_policy(empty, MissingProviders::FillFromCatalog).is_err());
    }

    #[test]
    fn default_enabled_is_the_single_source_for_defaults() {
        for id in ProviderId::ALL {
            let row = Settings::defaults()
                .providers
                .into_iter()
                .find(|p| p.id.0 == id)
                .expect("every catalog provider present");
            assert_eq!(row.enabled, default_enabled(id), "{id}");
        }
        assert!(!default_enabled(ProviderId::Antigravity));
        assert!(default_enabled(ProviderId::Claude));
    }

    #[test]
    fn only_claude_and_codex_start_enabled() {
        assert!(default_enabled(ProviderId::Claude));
        assert!(default_enabled(ProviderId::Codex));
        assert!(!default_enabled(ProviderId::Grok));
        assert!(!default_enabled(ProviderId::Antigravity));
    }

    #[test]
    fn legacy_reminder_minutes_is_tolerated_on_read_and_dropped_on_write() {
        let doc = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true,"reminderMinutes":120}}"#;
        let parsed = Settings::parse_strict(doc).unwrap();
        assert!(parsed.notifications.enabled);
        let line = parsed.to_canonical_json_line().unwrap();
        assert!(!line.contains("reminderMinutes"), "{line}");
        assert!(
            line.contains(r#""notifications":{"enabled":true}"#),
            "{line}"
        );
    }

    #[test]
    fn legacy_reminder_minutes_rejects_a_value_no_release_wrote() {
        for bad in ["5", "1441", "\"120\"", "12.5", "null"] {
            let doc = format!(
                r#"{{"schemaVersion":1,"providers":[{{"id":"claude","enabled":true}},{{"id":"codex","enabled":true}},{{"id":"grok","enabled":true}},{{"id":"antigravity","enabled":false}}],"display":{{"metric":"remaining"}},"refreshIntervalSeconds":60,"notifications":{{"enabled":true,"reminderMinutes":{bad}}}}}"#
            );
            let err = Settings::parse_strict(doc.as_bytes()).unwrap_err();
            assert!(
                err.message().contains("reminderMinutes"),
                "{bad}: {}",
                err.message()
            );
        }
    }

    #[test]
    fn legacy_updates_block_is_tolerated_on_read_and_dropped_on_write() {
        let doc = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":false},{"id":"grok","enabled":false},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"updates":{"automatic":false}}"#;
        let parsed = Settings::parse_strict(doc).unwrap();
        assert_eq!(parsed, Settings::defaults());
        let line = parsed.to_canonical_json_line().unwrap();
        assert!(!line.contains("updates"), "{line}");

        let doc_true = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":false},{"id":"grok","enabled":false},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"updates":{"automatic":true}}"#;
        Settings::parse_strict(doc_true).unwrap();
    }

    #[test]
    fn legacy_amp_provider_entry_is_discarded_and_antigravity_still_gets_filled() {
        let doc =
            include_bytes!("../../tests/fixtures/settings-v1/legacy-amp-entry-tolerated.json");
        let (filled, injected) =
            Settings::parse_with_policy(doc, MissingProviders::FillFromCatalog).unwrap();
        assert!(injected);
        assert_eq!(filled.providers.len(), ProviderId::ALL.len());
        let antigravity = filled
            .providers
            .iter()
            .find(|p| p.id.0 == ProviderId::Antigravity)
            .expect("antigravity injected");
        assert!(!antigravity.enabled);
        let line = filled.to_canonical_json_line().unwrap();
        assert!(!line.contains("amp"), "{line}");
    }

    #[test]
    fn legacy_amp_provider_entry_rejected_under_strict_policy_missing_antigravity() {
        let doc =
            include_bytes!("../../tests/fixtures/settings-v1/legacy-amp-entry-tolerated.json");
        let err = Settings::parse_strict(doc).unwrap_err();
        assert!(err.message().contains("antigravity"), "{}", err.message());
        assert!(
            !err.message().contains("amp"),
            "amp must already be gone before validation runs: {}",
            err.message()
        );
    }

    #[test]
    fn amp_entry_with_extra_field_or_non_bool_enabled_is_not_silently_tolerated() {
        let extra_field = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true,"extra":1},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        let err = Settings::parse_strict(extra_field).unwrap_err();
        assert!(err.message().contains("invalid settings document"));

        let non_bool_enabled = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":"yes"},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        assert!(Settings::parse_strict(non_bool_enabled).is_err());
    }

    #[test]
    fn updates_block_rejects_unknown_key_non_boolean_automatic_and_non_object() {
        let unknown = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"updates":{"automatic":true,"channel":"beta"}}"#;
        let err = Settings::parse_strict(unknown).unwrap_err();
        assert!(err.message().contains("unknown updates key 'channel'"));

        let non_bool = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"updates":{"automatic":"yes"}}"#;
        let err = Settings::parse_strict(non_bool).unwrap_err();
        assert!(err.message().contains("automatic"), "{}", err.message());

        let empty = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"updates":{}}"#;
        let err = Settings::parse_strict(empty).unwrap_err();
        assert!(err.message().contains("updates.automatic is required"));

        let not_object = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"amp","enabled":true},{"id":"grok","enabled":true},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true},"updates":true}"#;
        let err = Settings::parse_strict(not_object).unwrap_err();
        assert!(err.message().contains("updates must be an object"));
    }

    #[test]
    fn display_window_toggles_default_true_and_round_trip() {
        let defaults = Settings::defaults();
        assert!(defaults.display.show_weekly);
        assert!(defaults.display.show_session);
        let line = defaults.to_canonical_json_line().unwrap();
        assert!(line.contains(r#""showWeekly":true"#), "{line}");
        assert!(line.contains(r#""showSession":true"#), "{line}");

        let legacy = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"grok","enabled":false},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        let parsed = Settings::parse_strict(legacy).unwrap();
        assert!(parsed.display.show_weekly);
        assert!(parsed.display.show_session);

        let custom = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"grok","enabled":false},{"id":"antigravity","enabled":false}],"display":{"metric":"used","showWeekly":false,"showSession":true},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        let parsed_custom = Settings::parse_strict(custom).unwrap();
        assert!(!parsed_custom.display.show_weekly);
        assert!(parsed_custom.display.show_session);

        let bad_weekly = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"grok","enabled":false},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining","showWeekly":"yes"},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        assert!(Settings::parse_strict(bad_weekly).is_err());

        let bad_session = br#"{"schemaVersion":1,"providers":[{"id":"claude","enabled":true},{"id":"codex","enabled":true},{"id":"grok","enabled":false},{"id":"antigravity","enabled":false}],"display":{"metric":"remaining","showSession":1},"refreshIntervalSeconds":60,"notifications":{"enabled":true}}"#;
        assert!(Settings::parse_strict(bad_session).is_err());
    }
}
