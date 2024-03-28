public class RestPreventivoResponseWrapper {
    public String status{get;set;}
    public String errorCode{get;set;}
    public String message{get;set;}
    public String preventivoId{get;set;}
    public String codicePreventivo{get;set;}

    public static Map<String,string> mapErrorCodeToMessage = new Map<String,String>{
        '200'   => 'OK',
        '500'   => 'Errore interno',
        '600'   => 'Nessun preventivo associato all\'id specificato',
        '601'   => 'Opportunity Id obbligatorio',
        '602'   => 'Owner Id obbligatorio',
        '603'   => 'Tipo obbligatorio',
        '604'   => 'Inserire almeno un gruppo offerta',
        '605'   => 'Descrizione Gruppo Offerta obbligatoria',
        '606'   => 'Prodotto obbligatorio',
        '607'   => 'Quantità obbligatoria',
        '608'   => 'Nome gruppo offerta obbligatorio',
        '609'   => 'Nessuna opportunity associata all\'id specificato',
        '610'   => 'Nessun utente associato all\'id specificato',
        '611'   => 'Alcun prodotto trovato',
        '612'   => 'Tipo non ammesso',
        '613'   => 'Nessun case associato al ticket number specificato',
        '614'   => 'Azione Gruppo Offerta obbligatoria',
        '615'   => 'Azione Gruppo Offerta non valida',
        '616'   => 'Nomi Gruppi Offerta Duplicati',
        '617'   => 'Azione non valida',
        '618'   => 'Nessun preventivista associato all\'id specificato',
        '619'   => 'Valore non valido per creazione in corso',
        '620'   => 'Nessun gruppo associato all\'id specificato',
        '621'   => 'Lo sconto base non può essere maggiore dello sconto finale' // BICSWT-828 20200928

    };

    public RestPreventivoResponseWrapper( String status, String errorCode, String message ){
        this.status = status;
        this.errorCode = errorCode;
        this.message = message;
    }

    public RestPreventivoResponseWrapper( String status, String errorCode){
        this.status = status;
        this.errorCode = errorCode;
        this.message = mapErrorCodeToMessage.get(errorCode);
    }
}