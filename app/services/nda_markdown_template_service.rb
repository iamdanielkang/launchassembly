class NdaMarkdownTemplateService
  def self.generate(contact:, effective_date: Date.current)
    party_b = contact.name
    party_b += ", #{contact.company.name}" if contact.company&.name.present?

    body = <<~MARKDOWN
      **Effective Date:** #{effective_date.strftime("%d %B %Y")}

      **Between:**
      - Launch Assembly ("Party A"), represented by Simon Thompson, Australia
      - #{party_b} ("Party B")

      ---

      ## 1. Definition of Confidential Information

      "Confidential Information" means any and all non-public information, including but not limited to technical, business, financial, customer, product, service, and operational information, software source code, algorithms, designs, specifications, documentation, trade secrets, know-how, inventions, processes, techniques, and any other proprietary information disclosed by either party (the "Disclosing Party") to the other party (the "Receiving Party"), whether disclosed orally, in writing, electronically, or by inspection of tangible objects, in connection with the software development project.

      ## 2. Obligations of the Receiving Party

      The Receiving Party agrees to: (a) hold all Confidential Information in strict confidence; (b) not disclose Confidential Information to any third party without the prior written consent of the Disclosing Party; (c) use Confidential Information solely for the purpose of the software development project between the parties; (d) protect Confidential Information using the same degree of care it uses to protect its own confidential information, but in no event less than reasonable care; and (e) limit access to Confidential Information to those of its employees, contractors, and agents who need to know such information for the purposes of the project and who are bound by confidentiality obligations no less restrictive than those contained herein.

      ## 3. Exclusions from Confidential Information

      Confidential Information does not include information that: (a) is or becomes publicly available through no fault of the Receiving Party; (b) was known to the Receiving Party prior to disclosure by the Disclosing Party, as evidenced by written records; (c) is independently developed by the Receiving Party without use of or reference to the Confidential Information; (d) is rightfully received from a third party without restriction on disclosure; or (e) is required to be disclosed by law, regulation, or court order, provided that the Receiving Party gives the Disclosing Party prompt written notice of such requirement and cooperates with the Disclosing Party's efforts to obtain a protective order.

      ## 4. Intellectual Property

      All intellectual property rights in any software, code, designs, or other materials developed under the project shall be governed by a separate agreement between the parties. This NDA does not grant either party any rights to the other party's intellectual property except as necessary to fulfil the obligations of the project.

      ## 5. Term

      This Agreement shall remain in effect for a period of two (2) years from the Effective Date, unless terminated earlier by either party upon thirty (30) days' written notice to the other party. The obligations of confidentiality shall survive termination of this Agreement for a period of two (2) years following such termination.

      ## 6. Return of Materials

      Upon termination of this Agreement or upon request by the Disclosing Party, the Receiving Party shall promptly return or destroy all copies of Confidential Information in its possession or control, and shall certify in writing that it has done so.

      ## 7. No Licence

      Nothing in this Agreement grants either party any licence or right to use the other party's Confidential Information except as expressly set forth herein. No licence under any patent, copyright, trademark, or trade secret is granted or implied by the disclosure of Confidential Information.

      ## 8. Remedies

      The parties acknowledge that a breach of this Agreement may cause irreparable harm for which monetary damages may be inadequate. Accordingly, the Disclosing Party shall be entitled to seek equitable relief, including injunction and specific performance, in addition to any other remedies available at law or in equity.

      ## 9. Governing Law

      This Agreement shall be governed by and construed in accordance with the laws of Australia. Any disputes arising under or in connection with this Agreement shall be subject to the exclusive jurisdiction of the courts of Australia.

      ## 10. Miscellaneous

      This Agreement constitutes the entire agreement between the parties with respect to the subject matter hereof and supersedes all prior negotiations, representations, warranties, commitments, and agreements. This Agreement may not be amended except by a written instrument signed by both parties. If any provision of this Agreement is held to be invalid or unenforceable, the remaining provisions shall remain in full force and effect. The failure of either party to enforce any provision of this Agreement shall not constitute a waiver of such provision or the right to enforce it at a later time.
    MARKDOWN

    { title: "Non-Disclosure Agreement", body: body }
  end
end
