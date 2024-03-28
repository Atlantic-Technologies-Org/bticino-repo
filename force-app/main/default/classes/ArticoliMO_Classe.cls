/**
*   Autore:         Andrea Borsani
*   Data creazione: 15/12/2015
*   Descrizione:    Contiene le logiche relative all'oggetto Z_Articoli_MO__c
*
*   Modifica:       
**/
public class ArticoliMO_Classe {

    //15/12/2015:ABorsani: gestione numerazione per esportazione eSic
    //  NOTA: la numerazione deve essere distinta da quella delle righe MDN per evitare conflitti su eSic
    public static void valorizzaCampi(List<Z_Articoli_MO__c> listNew, Map<Id, Z_Articoli_MO__c> mapOld){
        
        Map<Id, List<Z_Articoli_MO__c>> mapArtMO = new Map<Id, List<Z_Articoli_MO__c>>();
        boolean isUpdate = (mapOld!=null);
        
        //Raggruppamento righe per trattativa
        for(Z_Articoli_MO__c artMO: listNew)
            if(String.isBlank(artMO.Z_Cod_ArtMO__c) || (isUpdate && artMO.Z_Cod_ArtMO__c!=mapOld.get(artMO.Id).Z_Cod_ArtMO__c))
                if(!mapArtMO.containsKey(artMO.Trattativa__c))
                    mapArtMO.put(artMO.Trattativa__c, new List<Z_Articoli_MO__c>{artMO});
                else
                    mapArtMO.get(artMO.Trattativa__c).add(artMO);
            else
                if(String.isBlank(artMO.Z_CodArtMoUnivoco__c))
                    //Impostazione codice univoco
                    Util_ArticoliMO.codArtMOUnivoco(artMO);
        
        if(!mapArtMO.isEmpty()){
            
            String maxNum, idTrat, artMOMaxNum;
            List<Z_Articoli_MO__c> listArtMoTmp;
            integer i;
            boolean isPadZero;
            
            for(AggregateResult ar: [select MAX(Z_Cod_ArtMO__c) sMaxNum, MAX(Z_CodArtMONum__c) intMaxNum, Trattativa__c trat from Z_Articoli_MO__c where Trattativa__c in :mapArtMO.keySet() group by Trattativa__c]){
                                        
                maxNum = (String) ar.get('sMaxNum');
                idTrat = (String) ar.get('trat');
                
                isPadZero   = maxNum.startsWith('0');
                i           = integer.valueOf((decimal)ar.get('intMaxNum'));
                
                //Rimozione trattativa dalla mappa per identificare se le righe appena inserite siano le prime della trattativa
                // oppure appartengono ad un blocco di dati successivo
                listArtMoTmp = mapArtMO.remove(idTrat);
                
                artMOMaxNum = String.valueOf(i + listArtMoTmp.size());
                
                for(Z_Articoli_MO__c artMO: listArtMoTmp){
                
                    i++;
                    artMO.Z_Cod_ArtMO__c = (!isPadZero? (''+i) : String.valueOf(i).leftPad(RigheMDN.maxLen).replace(' ','0'));

                    //Impostazione codice univoco
                    Util_ArticoliMO.codArtMOUnivoco(artMO);
                }
            } //for(AggregateResult ar:
            
            //Ci sono trattative a cui aggiungono le righe MDN per la prima volta
            if(!mapArtMO.isEmpty()){
                
                for(List<Z_Articoli_MO__c> listArtMO: mapArtMO.values()){
                    
                    //Per evitare il confilitto con la numerazione delle righe MDN, il contatore parte da 9999
                    i = 9999;
                    for(Z_Articoli_MO__c artMO: listArtMO){
                        
                        i++;
                        artMO.Z_Cod_ArtMO__c = ''+i;
                        
                        //Impostazione codice univoco
                        Util_ArticoliMO.codArtMOUnivoco(artMO);
                    }
                }
            } //if(!mapArtMO.isEmpty())
            
        } //if(!mapArtMO.isEmpty())
    }
    
}