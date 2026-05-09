<!-- 3d3cbee2-5f86-4eea-a653-180bdfe9c47a 1b89b46d-3d97-486d-99fb-e6257b0e7f11 -->
# Launch Assembly Landing Page - Warm Modern SaaS

## Creative Direction

**Aesthetic: Warm, Confident, Refined**

A premium dark theme with warmth and personality - modern SaaS that feels human and trustworthy:

- **Color palette**: Deep slate base (#0f1419), warm amber accent (#f59e0b), soft cream for contrast
- **Typography**: Instrument Sans for body + Bricolage Grotesque for distinctive headlines (both Google Fonts, modern but not overused)
- **Texture**: Subtle noise/grain overlay for depth, avoiding flat sterile look
- **Cards**: Soft borders with gentle glow on hover, subtle glass-morphism
- **Motion**: Smooth fade-ins on scroll, gentle hover lifts, refined not flashy
- **Spacing**: Generous whitespace, content breathes

Professional and credible for B2B, with enough warmth and craft to feel distinctive.

## Technical Implementation

### 1. Backend Setup

- `Lead` model: name, email, phone, project_description
- `PagesController#home` for landing page
- `LeadsController#create` for form submissions
- Routes: root path + leads create

### 2. Landing Page Sections

1. **Hero** - Bold headline, subheadline, primary CTA, subtle background gradient
2. **How It Works** - 4 feature cards explaining the approach
3. **Projects** - Portfolio grid showcasing previous work
4. **Process** - Visual timeline of the 7-step process
5. **About** - Personal section building trust
6. **FAQ** - Accordion with common questions
7. **Contact** - Lead capture form with validation

### 3. Key Files

| File | Purpose |
|------|---------|
| `app/views/pages/home.html.erb` | Main landing page |
| `app/controllers/pages_controller.rb` | Landing controller |
| `app/controllers/leads_controller.rb` | Form handling |
| `app/models/lead.rb` | Lead model |
| `db/migrate/*_create_leads.rb` | Database migration |
| `app/assets/tailwind/application.css` | Custom styles, fonts, CSS animations |
| `app/javascript/controllers/faq_controller.js` | FAQ accordion |
| `app/javascript/controllers/form_controller.js` | Form validation/submission |

### 4. Visual Features

- Gradient mesh background in hero (subtle amber/slate blend)
- Noise texture overlay via CSS
- Staggered entrance animations (CSS animation-delay)
- Smooth accordion expand/collapse
- Form with inline validation styling
- Hover states with soft amber glow
- Responsive design mobile-first

### To-dos

- [ ] Create Lead model, migration, and controllers for pages and leads
- [ ] Update application layout and Tailwind config with fonts, colors, and base styles
- [ ] Build the complete landing page with all sections and animations
- [ ] Add Stimulus controllers for FAQ accordion and form interactions
- [ ] Run migration to create leads table