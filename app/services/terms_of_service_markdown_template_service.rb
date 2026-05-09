class TermsOfServiceMarkdownTemplateService
  def self.generate(contact:, effective_date: Date.current)
    client = contact.name
    client += ", #{contact.company.name}" if contact.company&.name.present?

    body = <<~MARKDOWN
      **Effective Date:** #{effective_date.strftime("%d %B %Y")}

      **Between:**
      - Launch Assembly ("Provider"), represented by Simon Thompson, Australia
      - #{client} ("Client")

      ---

      ## 1. Scope of Services

      The Provider will perform the software development services agreed in writing with the Client (the "Services"), as described in the corresponding proposal, statement of work, or engagement letter. These Terms apply to all Services unless the parties agree otherwise in writing. If a specific engagement document conflicts with these Terms, the engagement document prevails for that engagement.

      ## 2. Fees and Payment

      The Client will pay the fees set out in the relevant proposal or invoice. Unless stated otherwise, all amounts are in Australian Dollars and are inclusive of GST. Invoices are payable within seven (7) days of the invoice date. Overdue amounts may attract interest at the Reserve Bank of Australia cash rate plus 4% per annum, calculated daily, until paid. The Provider may suspend the Services if any amount is more than fourteen (14) days overdue.

      ## 3. Client Responsibilities

      The Client will: (a) provide accurate and timely information, content, access, and decisions reasonably required for the Provider to perform the Services; (b) review deliverables and provide feedback within agreed timeframes; (c) ensure that any materials supplied by the Client do not infringe third-party rights; and (d) make appointed personnel reasonably available to the Provider for the duration of the engagement. Delay caused by the Client may shift agreed timeframes and result in additional fees.

      ## 4. Changes to Scope

      Either party may request changes to the agreed scope. Changes must be agreed in writing (email is sufficient). The Provider may revise fees, timeframes, and deliverables to reflect any agreed change. Work outside the agreed scope is chargeable at the Provider's standard hourly rate, unless otherwise agreed.

      ## 5. Intellectual Property

      Ownership of project deliverables is governed by the IP Agreement signed (or to be signed) by the parties for the engagement. If no IP Agreement is signed, ownership of project deliverables transfers to the Client on full payment, subject to the Provider's retained ownership of any pre-existing materials, open source components, and general know-how. Nothing in these Terms grants the Client any rights in the Provider's trademarks, brand, or business systems.

      ## 6. Confidentiality

      Each party must keep confidential the other party's non-public information disclosed in connection with the Services. This clause does not override any separate non-disclosure agreement between the parties, which continues in force.

      ## 7. Privacy and Data

      Each party will comply with applicable Australian privacy laws (including the Privacy Act 1988 (Cth) where it applies) in handling any personal information exchanged in the course of the Services. The Provider will use reasonable security measures to protect Client data in its possession but does not guarantee that systems will be free from unauthorised access. Where the Client provides personal information of third parties to the Provider, the Client warrants it has the necessary authority to do so.

      ## 8. Warranties

      The Provider warrants that the Services will be performed with due care, skill, and diligence consistent with industry practice. To the extent permitted by law, all other warranties (express, implied, statutory, or otherwise) are excluded.

      ## 9. Limitation of Liability

      To the maximum extent permitted by law, the Provider's total aggregate liability arising out of or in connection with the Services (whether in contract, tort, equity, statute, or otherwise) is limited to the fees paid by the Client to the Provider under the relevant engagement in the twelve (12) months immediately preceding the event giving rise to the claim. In no event is the Provider liable for any indirect, special, consequential, or incidental loss, including loss of profits, revenue, data, goodwill, or business opportunity. Nothing in these Terms excludes or limits any liability that cannot be excluded or limited under the Australian Consumer Law or other applicable law.

      ## 10. Indemnity

      The Client indemnifies the Provider against all loss, damage, cost, and expense suffered or incurred by the Provider arising from: (a) any claim that materials supplied by the Client infringe a third party's rights; (b) the Client's breach of these Terms; or (c) the Client's negligent or wrongful acts or omissions in connection with the Services.

      ## 11. Termination

      Either party may terminate the engagement on fourteen (14) days' written notice to the other party. Either party may terminate immediately by written notice if the other party: (a) commits a material breach of these Terms and fails to remedy the breach within fourteen (14) days of receiving written notice of it; or (b) becomes insolvent, enters administration, or is unable to pay its debts as they fall due. On termination, the Client will pay the Provider for all Services performed and expenses incurred up to the date of termination.

      ## 12. Force Majeure

      Neither party is liable for any failure or delay in performing its obligations (other than payment obligations) caused by an event outside its reasonable control, including acts of God, natural disasters, war, civil unrest, government action, pandemic, or large-scale infrastructure failure. The affected party must notify the other party promptly and use reasonable efforts to resume performance as soon as practicable.

      ## 13. Dispute Resolution

      If a dispute arises out of or in connection with these Terms, the parties will first try in good faith to resolve it by direct discussion. If the dispute is not resolved within thirty (30) days, either party may refer the dispute to mediation administered by the Resolution Institute under its standard mediation rules, with the seat of mediation in Brisbane, Queensland. Nothing in this clause prevents either party from seeking urgent equitable or injunctive relief from a court.

      ## 14. Governing Law and Jurisdiction

      These Terms are governed by the laws of Queensland, Australia. The parties submit to the exclusive jurisdiction of the courts of Queensland and the courts of appeal from them.

      ## 15. General

      These Terms, together with the relevant proposal or statement of work, constitute the entire agreement between the parties on the subject of the Services and supersede all prior discussions. Amendments must be in writing signed by both parties (email confirmation is sufficient). If any clause is held invalid or unenforceable, the remaining clauses continue in full force. A waiver of a right under these Terms is only effective if it is in writing. The Provider may assign or subcontract its rights and obligations on written notice to the Client; the Client may not assign without the Provider's prior written consent.
    MARKDOWN

    { title: "Terms of Service", body: body }
  end
end
