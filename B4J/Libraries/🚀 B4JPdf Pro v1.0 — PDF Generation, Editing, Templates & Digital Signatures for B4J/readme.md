### 🚀 B4JPdf Pro v1.0 — PDF Generation, Editing, Templates & Digital Signatures for B4J by fernando1987
### 11/18/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172620/)

[HEADING=2]![](https://www.b4x.com/android/forum/attachments/174974)[/HEADING]  
I'm happy to introduce **B4JPdf Pro**, a PDF library developed for B4J that brings together document generation, PDF processing, visual editing, charts, tables, templates, and digital signatures.  
  
The goal is simple: provide B4J developers with a comprehensive set of PDF tools without having to integrate all these features individually.  
  
[HEADING=3]📄 What can B4JPdf Pro do?[/HEADING]  
**Document creation and templates**  
  

- Create invoices, quotations, certificates, reports, receipts, and other PDF documents.
- Build reusable layouts with headers, footers, images, colors, and page decorations.
- Create tables with custom column widths, borders, colored cells, and merged columns.
- Add colored information boxes with text, icons, or images.
- Generate charts and QR codes.
- Explore 12 practical document templates in the example project.

**PDF reading and manipulation**  
  

- Open and display PDF documents.
- Navigate pages, zoom, and work with multiple documents.
- Extract text and embedded images.
- Merge, split, extract, delete, insert, and rotate pages.
- Add watermarks, page numbers, and text.
- Convert PDF pages to images.
- Fill supported AcroForm fields.
- Apply PDF password protection.

**Visual editing**  
  

- Work with editable text and image objects in the PDF viewer.
- Position and resize visual elements.
- Add images and signature appearances.
- Persist supported visual modifications to PDF documents through the provided editing callbacks.

**🌏 Multilingual PDF generation**  
  
B4JPdf Pro also supports Unicode text and TrueType fonts, including Noto CJK fonts for:  
  

- Simplified Chinese
- Traditional Chinese
- Japanese
- Korean

You can load compatible fonts, check character coverage, and generate multilingual PDF documents.  
  
This is particularly useful when creating invoices, reports, contracts, or business documents for international applications.  
  
**🔏 Digital signatures**  
  
B4JPdf Pro supports visible and invisible PDF digital signatures using file-based **P12/PFX certificates**.  
  
These are the signing methods I have tested.  
  
[HEADING=3]⚠️ Important limitations and requirements[/HEADING]  
I want to be clear about what this library does and what it does not claim to do.  
  

- **Hardware USB tokens, smartcards, and PKCS#11 signing have not been tested.** I cannot guarantee support for these methods.
- A visible signature image is not necessarily a cryptographic digital signature.
- Signature verification does not automatically establish certificate authority trust, revocation status, or legal validity.
- The table API supports horizontally merged cells. Vertical row merging is not currently documented as a supported public feature.
- Visual editing requires the application to handle persistence correctly. Not every possible PDF element is directly editable.
- Font support depends on the installed fonts and their actual character coverage.
- B4JPdf Pro is intended for **B4J with Java 19**, and requires the documented PDFBox, Bouncy Castle, and other dependencies.
- The example templates are demonstration layouts, not certified tax or government document formats.

[HEADING=3]📚 Documentation and examples[/HEADING]  
The documentation includes practical guides covering document creation, templates, tables, PDF processing, Unicode fonts, the viewer, and P12/PFX signatures.  
  
An AI coding Skill is also available to help compatible coding assistants work with the public API.  
  
Documentation: <https://b4xapp.com/docs/b4jpdf>  
  
[HEADING=3]🎉 Special Launch Price[/HEADING]  
**$29.99 USD** — introductory price  
  
Regular price: **$40.00 USD**  
  
Product page: <https://b4xapp.com/es/producto/412>  
  
I hope this library helps other B4J developers build more complete PDF solutions while saving development time.  
  
As always, feedback and suggestions from the B4X community are welcome!  
  
**Developed by B4XAPP.**