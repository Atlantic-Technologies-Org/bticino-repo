/**
*	Autore:			Roberto Dell'Acqua	
*	Data creazione: 25/08/2017
*	Descrizione:	Contiene variabili/metodi di utilità dei Contatti
*
**/
public with sharing class Util_Contact {
	
	public static String Stato_RichEliminazione  ='Richiesta Eliminazione';
	
    public static String Error_RichEliminazione  ='Compilare il campo Motivo della richiesta di eliminazione presente nella sezione Richiesta Eliminazione';
    
	// Roberto 12/01/2018 in seguito a modifica classe Contatto è inutilizzata
	//26/02/2018:ABorsani:ripristinata per CRM-936:Segnalazione nominativo doppio su cliente diverso
	public static String MotivoEliminND = 'Non Definito';
	//
}