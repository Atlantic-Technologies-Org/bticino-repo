/* 
 * Autore: Alessandro Carrega
 * Data: 09/04/2008 - 09.23
 *
 */
public abstract class Page_Carica {
    
    public enum State {
        Load,
        ConfirmSave,
        Results,
        ContinueSave
    }
    
    protected String testata;
    
    protected State        current_state;   
    private   final String     return_url;
    protected final Document       doc;    
    protected ExtendedStringList righe;
    protected String       separator;   
    
    protected String init_info_message;
    
    protected Map<String, sObject>  map_testata;
    
    public Boolean isStateLoad         { get { return this.current_state == State.Load;         } }
    public Boolean isStateConfirmSave  { get { return this.current_state == State.ConfirmSave;  } }
    public Boolean isStateResults      { get { return this.current_state == State.Results;      } }
    public Boolean isStateContinueSave { get { return this.current_state == State.ContinueSave; } }
        
    protected Page_Carica(ApexPages.StandardController controller, Schema.sObjectType obj_type, String init_info_msg) {
        this.current_state = State.Load;
        this.return_url = obj_type.getDescribe().getKeyPrefix();
        this.doc = (Document) controller.getRecord();
        this.init_info_message = init_info_msg;
        if (this.init_info_message != null) this.showInfoMessage(this.init_info_message);
    }
    
    protected void reset() {
        this.current_state = State.Load;
        this.doc.Body = null;
        this.map_testata.clear();
        if (this.init_info_message != null) this.showInfoMessage(this.init_info_message);
    }
    
    protected void showErrorMessage(String error_msg) {
       System.Debug( error_msg );
        this.reset();
        ApexPages.addMessage( new ApexPages.Message( ApexPages.Severity.ERROR, error_msg ) );         
    }
    
    protected void showErrorMessageNoReset(String error_msg) {
        ApexPages.addMessage( new ApexPages.Message( ApexPages.Severity.ERROR, error_msg ) );
    } 
    
    protected void showInfoMessage(String info_msg) {
        ApexPages.addMessage( new ApexPages.Message( ApexPages.Severity.INFO, info_msg ) );
    }
    
    protected void showWarningMessage(String warning_msg) {
        ApexPages.addMessage( new ApexPages.Message( ApexPages.Severity.WARNING, warning_msg ) );
    }
    
    public PageReference cancel() {
        if (this.current_state == State.ConfirmSave) {
            this.reset();
            return null;            
        } else {
            return new PageReference('/' + this.return_url).setRedirect(true);  
        }
    }
    
    public enum DOCFORMAT { WITH_HEADER, WITHOUT_HEADER }
    
    public Boolean checkDocument(String FORMATO, DOCFORMAT doc_format) {
        // Controllo se è stato caricato un file
        if (this.doc.Body == null) {
            this.showErrorMessage('Prima di cliccare su Carica è necessario selezionare un file.');
            return false;
        }

        // righe contenuto file
        this.righe = new ExtendedStringList(this.doc.Body.toString(), '\n');
            
        if (this.righe.hasNext() == false) {
            this.showErrorMessage('Documento non valido. Caricare un altro documento.');
            return false;
        }
            
        if (this.righe.hasMoreElements() == false && doc_format == DOCFORMAT.WITH_HEADER) {
            this.showErrorMessage('Formato non riconosciuto. Caricare un altro documento.');
            return false;
        }
            
        // estraggo testata;
        if (doc_format == DOCFORMAT.WITH_HEADER) {
            this.testata = (String) this.righe.removeCurrent();
        } else {
            this.testata = (String) this.righe.getNext();
        }
                  
        // Controllo se il formato è valido        
        if (testata.length() > FORMATO.length() && testata.startsWith(FORMATO)) {
            this.separator = '\\' + testata.substring(FORMATO.length(), FORMATO.length() + 1);
        } else {
            this.showErrorMessage('Formato non riconosciuto. Caricare un altro documento.');
            return false;
        }
        
        return true;
    }
}