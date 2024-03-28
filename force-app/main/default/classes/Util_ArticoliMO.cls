/**
*   Autore:         Andrea Borsani
*   Data creazione: 15/12/2015
*   Descrizione:    Classe con metodi/classi di utilità per gli articoli MO
*
**/
public class Util_ArticoliMO {

    //15/12/2015:ABorsani: utilizzato per univocità numero progressivo all'interno della trattativa
    public static void codArtMOUnivoco(Z_Articoli_MO__c artMO){
        
        artMO.Z_CodArtMoUnivoco__c = artMO.Trattativa__c+'_'+artMO.Z_Cod_ArtMO__c;
    }
}