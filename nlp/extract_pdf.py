import sys
import os

try:
    import fitz  # PyMuPDF
except ImportError:
    try:
        import PyPDF2
    except ImportError:
        print("ERROR: PyMuPDF or PyPDF2 is required to parse PDFs. Run: pip install PyMuPDF", file=sys.stderr)
        sys.exit(1)

def extract_text_pypdf2(filepath):
    import PyPDF2
    text = ""
    try:
        with open(filepath, "rb") as f:
            reader = PyPDF2.PdfReader(f)
            for page in reader.pages:
                text += page.extract_text() + "\n"
        return text
    except Exception as e:
        print(f"ERROR: Failed to read PDF with PyPDF2: {e}", file=sys.stderr)
        sys.exit(1)

def extract_text_fitz(filepath):
    import fitz
    text = ""
    try:
        doc = fitz.open(filepath)
        for page in doc:
            text += page.get_text() + "\n"
        return text
    except Exception as e:
        print(f"ERROR: Failed to read PDF with PyMuPDF: {e}", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Usage: python extract_pdf.py <file.pdf>")
        sys.exit(1)
        
    filepath = sys.argv[1]
    if not os.path.exists(filepath):
        print(f"ERROR: File not found: {filepath}", file=sys.stderr)
        sys.exit(1)
        
    if "fitz" in sys.modules:
        text = extract_text_fitz(filepath)
    elif "PyPDF2" in sys.modules:
        text = extract_text_pypdf2(filepath)
    else:
        text = ""
        
    # output the extracted text to stdout
    print(text)
