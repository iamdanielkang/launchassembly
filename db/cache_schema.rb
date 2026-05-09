# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_29_013744) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "blog_posts", force: :cascade do |t|
    t.text "body", default: "", null: false
    t.datetime "created_at", null: false
    t.string "meta_description"
    t.datetime "published_at"
    t.string "slug", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["published_at"], name: "index_blog_posts_on_published_at"
    t.index ["slug"], name: "index_blog_posts_on_slug", unique: true
  end

  create_table "companies", force: :cascade do |t|
    t.string "abn"
    t.datetime "created_at", null: false
    t.string "domain"
    t.string "name", null: false
    t.boolean "portal_enabled", default: false, null: false
    t.string "portal_token"
    t.datetime "updated_at", null: false
    t.string "website"
    t.string "xero_contact_id"
    t.index "lower((name)::text)", name: "index_companies_on_lower_name"
    t.index ["domain"], name: "index_companies_on_domain", unique: true
    t.index ["portal_token"], name: "index_companies_on_portal_token", unique: true
    t.index ["xero_contact_id"], name: "index_companies_on_xero_contact_id", unique: true
  end

  create_table "contacts", force: :cascade do |t|
    t.datetime "archived_at"
    t.string "claim_token"
    t.datetime "claimed_at"
    t.bigint "company_id"
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.integer "lead_score"
    t.string "name", null: false
    t.string "phone"
    t.text "project_description", null: false
    t.string "source", default: "home"
    t.string "stripe_customer_id"
    t.datetime "updated_at", null: false
    t.index ["archived_at"], name: "index_contacts_on_archived_at"
    t.index ["claim_token"], name: "index_contacts_on_claim_token", unique: true
    t.index ["claimed_at"], name: "index_contacts_on_claimed_at"
    t.index ["company_id"], name: "index_contacts_on_company_id"
    t.index ["created_at"], name: "index_contacts_on_created_at"
    t.index ["email"], name: "index_contacts_on_email"
    t.index ["source"], name: "index_contacts_on_source"
    t.index ["stripe_customer_id"], name: "index_contacts_on_stripe_customer_id", unique: true
  end

  create_table "documents", force: :cascade do |t|
    t.text "body", default: "", null: false
    t.bigint "contact_id", null: false
    t.datetime "created_at", null: false
    t.string "document_type", default: "generic", null: false
    t.bigint "opportunity_id", null: false
    t.boolean "requires_signature", default: true, null: false
    t.datetime "shared_at"
    t.datetime "signed_at"
    t.string "signed_ip"
    t.string "signee_name"
    t.string "status", default: "draft", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["contact_id"], name: "index_documents_on_contact_id"
    t.index ["document_type"], name: "index_documents_on_document_type"
    t.index ["opportunity_id"], name: "index_documents_on_opportunity_id"
    t.index ["status"], name: "index_documents_on_status"
  end

  create_table "invoices", force: :cascade do |t|
    t.integer "amount_cents", null: false
    t.bigint "contact_id", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "aud", null: false
    t.string "description", null: false
    t.bigint "opportunity_id", null: false
    t.datetime "paid_at"
    t.string "status", default: "draft", null: false
    t.string "stripe_hosted_invoice_url"
    t.string "stripe_invoice_id"
    t.string "stripe_invoice_pdf_url"
    t.datetime "updated_at", null: false
    t.string "xero_invoice_id"
    t.string "xero_invoice_number"
    t.string "xero_online_invoice_url"
    t.index ["contact_id"], name: "index_invoices_on_contact_id"
    t.index ["opportunity_id"], name: "index_invoices_on_opportunity_id"
    t.index ["status"], name: "index_invoices_on_status"
    t.index ["stripe_invoice_id"], name: "index_invoices_on_stripe_invoice_id", unique: true
    t.index ["xero_invoice_id"], name: "index_invoices_on_xero_invoice_id", unique: true
  end

  create_table "notes", force: :cascade do |t|
    t.text "body", null: false
    t.bigint "company_id"
    t.bigint "contact_id"
    t.datetime "created_at", null: false
    t.bigint "opportunity_id"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["company_id"], name: "index_notes_on_company_id"
    t.index ["contact_id"], name: "index_notes_on_contact_id"
    t.index ["opportunity_id"], name: "index_notes_on_opportunity_id"
    t.index ["user_id"], name: "index_notes_on_user_id"
    t.check_constraint "contact_id IS NOT NULL OR company_id IS NOT NULL OR opportunity_id IS NOT NULL", name: "notes_attachable_present"
  end

  create_table "opportunities", force: :cascade do |t|
    t.date "close_date_estimate"
    t.bigint "company_id"
    t.bigint "contact_id"
    t.datetime "created_at", null: false
    t.bigint "estimated_value_cents"
    t.datetime "lost_at"
    t.text "lost_reason"
    t.string "name", null: false
    t.string "stage", default: "new", null: false
    t.datetime "updated_at", null: false
    t.datetime "won_at"
    t.index ["company_id"], name: "index_opportunities_on_company_id"
    t.index ["contact_id"], name: "index_opportunities_on_contact_id"
    t.index ["lost_at"], name: "index_opportunities_on_lost_at"
    t.index ["stage"], name: "index_opportunities_on_stage"
    t.index ["won_at"], name: "index_opportunities_on_won_at"
    t.check_constraint "contact_id IS NOT NULL OR company_id IS NOT NULL", name: "opportunities_owner_present"
  end

  create_table "proposals", force: :cascade do |t|
    t.datetime "accepted_at"
    t.string "accepted_by"
    t.string "accepted_ip"
    t.text "body", default: "", null: false
    t.bigint "contact_id", null: false
    t.datetime "created_at", null: false
    t.bigint "opportunity_id", null: false
    t.datetime "shared_at"
    t.string "status", default: "draft", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["accepted_at"], name: "index_proposals_on_accepted_at"
    t.index ["contact_id"], name: "index_proposals_on_contact_id"
    t.index ["opportunity_id"], name: "index_proposals_on_opportunity_id"
    t.index ["status"], name: "index_proposals_on_status"
  end

  create_table "solid_cable_messages", force: :cascade do |t|
    t.binary "channel", null: false
    t.bigint "channel_hash", null: false
    t.datetime "created_at", null: false
    t.binary "payload", null: false
    t.index ["channel"], name: "index_solid_cable_messages_on_channel"
    t.index ["channel_hash"], name: "index_solid_cable_messages_on_channel_hash"
    t.index ["created_at"], name: "index_solid_cable_messages_on_created_at"
  end

  create_table "solid_cache_entries", force: :cascade do |t|
    t.integer "byte_size", null: false
    t.datetime "created_at", null: false
    t.binary "key", null: false
    t.bigint "key_hash", null: false
    t.binary "value", null: false
    t.index ["byte_size"], name: "index_solid_cache_entries_on_byte_size"
    t.index ["key_hash", "byte_size"], name: "index_solid_cache_entries_on_key_hash_and_byte_size"
    t.index ["key_hash"], name: "index_solid_cache_entries_on_key_hash", unique: true
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
    t.string "concurrency_key", null: false
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.bigint "job_id", null: false
    t.integer "priority", default: 0, null: false
    t.string "queue_name", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "error"
    t.bigint "job_id", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
    t.string "active_job_id"
    t.text "arguments"
    t.string "class_name", null: false
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "finished_at"
    t.integer "priority", default: 0, null: false
    t.string "queue_name", null: false
    t.datetime "scheduled_at"
    t.datetime "updated_at", null: false
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "queue_name", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "hostname"
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.text "metadata"
    t.string "name", null: false
    t.integer "pid", null: false
    t.bigint "supervisor_id"
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "job_id", null: false
    t.integer "priority", default: 0, null: false
    t.string "queue_name", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "job_id", null: false
    t.datetime "run_at", null: false
    t.string "task_key", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
    t.text "arguments"
    t.string "class_name"
    t.string "command", limit: 2048
    t.datetime "created_at", null: false
    t.text "description"
    t.string "key", null: false
    t.integer "priority", default: 0
    t.string "queue_name"
    t.string "schedule", null: false
    t.boolean "static", default: true, null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "job_id", null: false
    t.integer "priority", default: 0, null: false
    t.string "queue_name", null: false
    t.datetime "scheduled_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "expires_at", null: false
    t.string "key", null: false
    t.datetime "updated_at", null: false
    t.integer "value", default: 1, null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.bigint "contact_id"
    t.datetime "created_at", null: false
    t.datetime "current_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "generated_password_plain"
    t.datetime "last_sign_in_at"
    t.string "last_sign_in_ip"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["contact_id"], name: "index_users_on_contact_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "xero_connections", force: :cascade do |t|
    t.text "access_token"
    t.datetime "created_at", null: false
    t.datetime "expires_at"
    t.text "refresh_token"
    t.string "tenant_id"
    t.string "tenant_name"
    t.datetime "updated_at", null: false
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "contacts", "companies"
  add_foreign_key "documents", "contacts"
  add_foreign_key "documents", "opportunities"
  add_foreign_key "invoices", "contacts"
  add_foreign_key "invoices", "opportunities"
  add_foreign_key "notes", "companies"
  add_foreign_key "notes", "contacts"
  add_foreign_key "notes", "opportunities"
  add_foreign_key "notes", "users"
  add_foreign_key "opportunities", "companies"
  add_foreign_key "opportunities", "contacts"
  add_foreign_key "proposals", "contacts"
  add_foreign_key "proposals", "opportunities"
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "users", "contacts"
end
