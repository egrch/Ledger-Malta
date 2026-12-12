-- Manual migration to add @@unique constraints for v5.x schema compatibility
-- This fixes the UUID generation pattern from gen_random_uuid() to plain String @id()

BEGIN;

-- Model: UserAccounts
ALTER TABLE user_accounts 
ADD CONSTRAINT user_accounts_user_id_unique UNIQUE (userId);

-- Model: Account  
ALTER TABLE accounts 
ADD CONSTRAINT accounts_user_id_unique UNIQUE (userId);

-- Model: LedgerEntries
ALTER TABLE ledger_entries 
ADD CONSTRAINT ledger_entries_user_id_unique UNIQUE (userId);

-- Model: UserLedger
ALTER TABLE user_ledgers 
ADD CONSTRAINT user_ledgers_user_id_unique UNIQUE (userId);

-- Model: LedgerEntry
ALTER TABLE ledger_entry 
ADD CONSTRAINT ledger_entry_user_id_unique UNIQUE (userId);

-- Model: UserEntry
ALTER TABLE user_entries 
ADD CONSTRAINT user_entries_user_id_unique UNIQUE (userId);

-- Model: Users
ALTER TABLE users 
ADD CONSTRAINT users_id_unique UNIQUE (id);

-- Model: AccessPermission
ALTER TABLE access_permissions 
ADD CONSTRAINT access_permissions_permission_id_unique UNIQUE (permissionId);

-- Model: PermissionGroup
ALTER TABLE permission_groups 
ADD CONSTRAINT permission_groups_group_id_unique UNIQUE (groupId);

-- Model: Action
ALTER TABLE actions 
ADD CONSTRAINT actions_action_id_unique UNIQUE (actionId);

-- Model: SchemaOwnership
ALTER TABLE schema_ownership 
ADD CONSTRAINT schema_ownership_owner_id_unique UNIQUE (ownerId);

-- Model: UserAccessGrants
ALTER TABLE user_access_grants 
ADD CONSTRAINT user_access_grants_user_id_unique UNIQUE (userId);
ALTER TABLE user_access_grants 
ADD CONSTRAINT user_access_grants_user_name_unique UNIQUE (userName);

-- Model: Transactions
ALTER TABLE transactions 
ADD CONSTRAINT transactions_transaction_id_unique UNIQUE (transactionId);

-- Model: Reports
ALTER TABLE reports 
ADD CONSTRAINT reports_report_id_unique UNIQUE (reportId);

-- Model: Report
ALTER TABLE report 
ADD CONSTRAINT report_report_id_unique UNIQUE (reportId);

-- Model: ReportType
ALTER TABLE report_types 
ADD CONSTRAINT report_types_report_type_id_unique UNIQUE (reportTypeId);

-- Model: DateRange
ALTER TABLE date_ranges 
ADD CONSTRAINT date_ranges_id_unique UNIQUE (id);

COMMIT;
