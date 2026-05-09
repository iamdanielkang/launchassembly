class SuperAdmin::NotesController < SuperAdmin::BaseController
  def create
    @note = Note.new(note_params)
    @note.user = current_user

    if @note.save
      respond_to do |format|
        format.html { redirect_back(fallback_location: super_admin_root_path, notice: "Note added.") }
        format.turbo_stream
      end
    else
      redirect_back(fallback_location: super_admin_root_path,
                    alert: "Note could not be saved: #{@note.errors.full_messages.to_sentence}")
    end
  end

  def destroy
    @note = Note.find(params[:id])
    @note.destroy

    respond_to do |format|
      format.html { redirect_back(fallback_location: super_admin_root_path, notice: "Note deleted.") }
      format.turbo_stream
    end
  end

  private

  def note_params
    params.require(:note).permit(:body, :contact_id, :company_id, :opportunity_id)
  end
end
