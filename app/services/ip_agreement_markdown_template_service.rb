class IpAgreementMarkdownTemplateService
  def self.generate(contact:, effective_date: Date.current)
    client = contact.name
    client += ", #{contact.company.name}" if contact.company&.name.present?

    body = <<~MARKDOWN
      **Effective Date:** #{effective_date.strftime("%d %B %Y")}

      **Between:**
      - Launch Assembly ("Developer"), represented by Simon Thompson, Australia
      - #{client} ("Client")

      ---

      ## 1. Purpose

      This Agreement sets out the ownership of intellectual property created by the Developer for the Client in connection with the software development project (the "Project"). The Client wants to own everything the Developer builds for them, and this Agreement makes that ownership unambiguous.

      ## 2. Assignment of Project Deliverables

      Subject to full payment of all amounts owing under the related engagement, the Developer assigns to the Client, with effect from the date of creation, all right, title, and interest (including all Intellectual Property Rights) in and to all deliverables, work product, source code, designs, documentation, content, and other materials created specifically for the Client under the Project (the "Project Deliverables"). The assignment is worldwide, perpetual, irrevocable, and royalty-free, and includes the right to make derivative works.

      ## 3. Developer's Pre-Existing Materials

      The Developer may incorporate into the Project Deliverables certain pre-existing tools, libraries, frameworks, snippets, components, or know-how that the Developer owned or had a right to use before the Project, or that the Developer creates outside the scope of the Project (the "Pre-Existing Materials"). The Developer retains ownership of the Pre-Existing Materials and grants the Client a perpetual, worldwide, royalty-free, sublicensable licence to use, copy, modify, and distribute the Pre-Existing Materials solely as embedded in or used together with the Project Deliverables.

      ## 4. Open Source Components

      The Project Deliverables may include third-party open source components, each of which is licensed under its own terms. Nothing in this Agreement overrides those open source licences or assigns ownership of those components to the Client.

      ## 5. Moral Rights

      To the extent permitted by law, the Developer consents to all acts or omissions by the Client (and any person authorised by the Client) that would otherwise infringe the Developer's moral rights in the Project Deliverables, including the right of attribution and the right of integrity.

      ## 6. Warranties

      The Developer warrants that: (a) the Project Deliverables are the Developer's original work or, where they are not, the Developer has the right to assign or licence them as described in this Agreement; and (b) the Developer is not aware of any third-party claim that would prevent the Client from owning and using the Project Deliverables.

      ## 7. Further Assurances

      The Developer will, at the Client's reasonable request and expense, sign any further documents and take any further actions reasonably necessary to give effect to the assignment of the Project Deliverables — including registering or perfecting the Client's ownership in any jurisdiction.

      ## 8. Confidentiality

      Each party will keep confidential the terms of this Agreement and any non-public information of the other party disclosed in connection with the Project. This obligation does not override any separate confidentiality agreement between the parties, which continues in force.

      ## 9. Payment Condition

      The assignment in clause 2 is conditional on full payment of all amounts owing under the engagement. Until full payment is made, the Developer retains ownership of the Project Deliverables and grants the Client only a temporary licence to evaluate them. On full payment, ownership transfers automatically and retrospectively to the date of creation.

      ## 10. Governing Law

      This Agreement is governed by the laws of Queensland, Australia. The parties submit to the exclusive jurisdiction of the courts of Queensland and the courts of appeal from them.

      ## 11. Miscellaneous

      This Agreement is the entire agreement between the parties on the subject of intellectual property ownership for the Project and supersedes all prior discussions. It may only be amended in writing signed by both parties. If any clause is held invalid or unenforceable, the remaining clauses continue in full force. A failure to enforce a clause is not a waiver of the right to enforce it later.
    MARKDOWN

    { title: "Intellectual Property Agreement", body: body }
  end
end
