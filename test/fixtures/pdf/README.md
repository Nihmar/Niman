# PDF fixtures

- `password.pdf`: one blank page, RC4 128-bit, user password `secret`. Its
  information dictionary (an encrypted `Title` and `Author`) cannot be read
  without it. Made with PyPDF2 3.0.1 for `test/unit/shelf_pdf_reader_test.dart`.
