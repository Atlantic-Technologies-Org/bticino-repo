/**
*   Autore:         Andrea Borsani
*   Data creazione: 14/10/2015
*   Descrizione:    Contiene costanti e metdo di utilità dell'Accordo MHR
*   Ultima Modifica: 15/03/21
*   Classe di Test: Test_AccordiMHR,Test_Progetto_Classi
**/
public class Util_AccordoMHR {

    // Roberto 23/1/2019
    public static String AccSmart = 'Smart';

    public static String STAGE_Bozza        = 'Bozza';
    public static String STAGE_Acquisito    = 'Acquisito';
    // Roberto 20/04/2017 per nuovo stato accordo
    public static String STAGE_AcqNoFirma   = 'Acquisito senza Firma';
    public static String STAGE_Rifiutato    = 'Rifiutato';
    public static String STAGE_Annullato    = 'Annullato';
    public static String STAGE_InApprov     = 'In Approvazione';
    public static String STAGE_Revocato     = 'Revocato';
    public static String COntrCoMkt         = 'CO-Marketing (*)';
    public static String ContrUtilLogo      = 'Utilizzo del logo';
    public static String DescrUtilLogo      = 'Disponibilità dei loghi BTicino e MyHOME_Ready per utilizzo in attività di marketing e comunicazione';


    public static String ObbBt_A = 'Supporto alla preventivazione';
    public static String ObbBt_B = 'Supporto tecnico alla progettazione';
    public static String ObbBt_C = 'Collaborazione nella promozione dell’immobile';
    public static String ObbBt_D = 'Formazione commerciale';
    public static String ObbBt_E = 'Messa in servizio gratuita';
    // Roberto 16/01/2019
    //public static String ObbBt_F = 'Estensione garanzia a 5 anni';
    public static String ObbBt_F = 'Estensione garanzia';
    public static String ObbBt_G = 'Inserimento nel sito web di BTicino';
    public static String ObbBt_H = 'Disponibilità del logo BTicino per utilizzo in attività di marketing e comunicazione';

    // Titoli Stampa
    public static String prnTitleCopy = 'OGGETTO: Accordo di partnership Immobiliare - Copia non ufficiale';
    public static String prnTitle = 'OGGETTO: Accordo di partnership Immobiliare';

    // Primo indice
    public static String indexA = 'a) ';

    // Capitolo 3
    public static String obbImm_A = 'proporre prodotti BTicino per la realizzazione dell’impianto elettrico, domotico e videocitofonico sia nelle parti private che in quelle comuni (per approfondimenti vedere allegato B)';
    public static String obbImm_A1 = 'proporre prodotti BTicino per la realizzazione dell’impianto elettrico e videocitofonico sia nelle parti private che in quelle comuni (per approfondimenti vedere allegato B)';
    public static String obbImm_B = 'b) proporre alla clientela soluzioni  BTicino nel quadro delle predisposizioni previste.';

    // Array Indice Obblighi Bt
    public static String[] lIndexOBt = new String[] {'a)','b)','c)','d)','e)','f)','g)','h)'};

    // Array Descrizione Estesa Obblighi Bt
    public static String ObbBtExt_A = ' Supporto alla preventivazione per le soluzioni scelte;';
    public static String ObbBtExt_B = ' Supporto tecnico alla progettazione;';
    public static String ObbBtExt_C = ' Collaborazione nella promozione dell’immobile con attività di co-marketing, per la quale si veda l’articolo 5;';
    public static String ObbBtExt_D = ' Formazione commerciale ai venditori dell’immobiliare;';
    public static String ObbBtExt_E = ' Messa in servizio gratuita per il primo appartamento;';
    // Roberto 16/01/2019
    //public static String ObbBtExt_F = ' Estensione garanzia a 5 anni (per le condizioni fare riferimento all’allegato A);';
    public static String ObbBtExt_F = ' Estensione garanzia a ';
    public static String ObbBtExt_F1 = ' anni dalla data del rogito (per le condizioni fare riferimento all’allegato A);';
    public static String ObbBtExt_G = ' Inserimento nel sito web di BTicino, nella sezione Partnership Immobiliari, dell’intervento in oggetto con immagini, logo e riferimenti dell’immobiliare;';
    public static String ObbBtExt_H = ' Disponibilità del logo BTicino per utilizzo in attività di marketing e comunicazione;';

    public static String estGarM = ' My Home ';
    //Roberto 15/03/2021 public static String estGarS = ' LivingNOW with Netatmo ';
    public static String estGarS = ' Smart ';
    public static String estGar3MH = ' la garanzia estesa dovrà essere attivata dal proprietario dell’unità abitativa mediante l’invio a BTicino SpA dell’apposito modulo di attivazione, debitamente compilato in tutte le sue parti. Sarà cura di BTicino Spa fornirvi, alla sottoscrizione del presente accordo, un adeguato numero di moduli di attivazione che consegnerete ai titolari delle unità immobiliari all’atto del rogito;';
    public static String estGar4MH = ' l’utente avrà 12 mesi di tempo dalla data del rogito per completare la procedura di attivazione, dopo di che non avrà più diritto all’estensione di garanzia.';
}