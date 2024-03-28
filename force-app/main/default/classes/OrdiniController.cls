/**
*
* Autore:       Carmine Barbuto
* Data:         20/07/2011
* Descrizione:  Classe per collegare gli ordini in sostituzione anticipata
*        ai moduli intervento.
*              
**/
public class OrdiniController {
  
  
  //public List<CustomOrdine>   ordini    {get; set;}
  public Z_Intervento__c    modulo    {get; set;}
  
  public List<Z_Ordine__c>  unlinkedOrd  {get; set;}
  public List<Z_Ordine__c>  linkedOrder  {get; set;}
  
  public String  toLink           {get; set;}
  public String  toUnlink        {get; set;}
  public boolean  isBlocked        {get; set;}
  
  private RecordType rt;
  private User  catUser;
  private Utility__c ut; // RT SOST COME NOME
  
  public OrdiniController()
  {
    toLink = '';
    toUnlink = '';
    String moduloID = Apexpages.currentPage().getParameters().get('modulo');
    checkStato((Id)moduloID);

    ut = Utility__c.getInstance();
    rt = [SELECT Id FROM RecordType WHERE DeveloperName =: ut.RTSostAnticipata__c];
    
    // Scarico tutti gli ordini del CAT di appartenenza con campo Modulo Intervento vuoto
	reload();
    
  }
  
  //Verifica lo stato dell'ordine
  private boolean checkStato(Id moduloID){
    
    modulo = [SELECT Id,Z_Stato__c,Z_CAT__c FROM Z_Intervento__c WHERE Id =:moduloID];
    
    isBlocked = (modulo.Z_Stato__c<>Cost.ModInt_STAGE_BOZZA &&
           modulo.Z_Stato__c<>Cost.ModInt_STAGE_APERTO &&
           modulo.Z_Stato__c<>Cost.ModInt_STAGE_RIFIUTATO &&
           modulo.Z_Stato__c<>Cost.ModInt_STAGE_CHIUSO)? true : false;
    
    //22/05/2012:ABorsani: aggiunto controllo sullo stato "Chiuso"
    //11/06/2012:ABorsani: annullato per gestione ordini SA 
    String msg = 'E\' possibile operare quando lo stato del modulo intervento corrisponde '+
	                          'a "'+Cost.ModInt_STAGE_BOZZA+'","'+Cost.ModInt_STAGE_APERTO+'","'+
	                          Cost.ModInt_STAGE_RIFIUTATO+'" e "'+Cost.ModInt_STAGE_CHIUSO+'"';
    
    if(isBlocked)
      SystemMessage.messageWarning(msg);
    else
      SystemMessage.messageInfo(msg);
      
    return !isBlocked;
  }
  
  // METODO CHE COLLEGA L'ORDINE
  public void linkOrder() 
  {
    if(checkStato(modulo.Id)){
    
      Integer i = 0;
      Boolean found = false;
      for (Z_Ordine__c curr :unlinkedOrd) {
      	//system.debug('$$$ String.valueOf(curr.Id).substring(0,15): '+ String.valueOf(curr.Id).substring(0,15)+
      	//			 ' - toLink.substring(0,15): '+toLink.substring(0,15));
        if (String.valueOf(curr.Id).substring(0,15) == toLink.substring(0,15)) {
          found = true;
          break;
        }
        i++;
      }
      if (found) {
        try{
          Z_Ordine__c ord = [select id,Z_ModuloIntervento__c 
                     from Z_Ordine__c 
                     where id= :unlinkedOrd.get(i).Id  and Z_ModuloIntervento__c=null
                     for update];
          ord.Z_ModuloIntervento__c = modulo.Id;
          update ord;
        }catch(Exception e){
        	system.debug('$$$ errore '+e);
        	SystemMessage.messageError(SystemMessage.getWellFormedMessage(e));
        }
        //unlinkedOrd.get(i).Z_ModuloIntervento__c = modulo.Id;
        //update unlinkedOrd.get(i);
        
        
        
      }
       reload();
      //Pagereference pageM = new Pagereference('/' + modulo.Id);
      //return pageM;
    } //if(checkStato(modulo.Id)){
  }
  
  // METODO CHE SCOLLEGA L'ORDINE
  public void unlinkOrder() 
  {
    if(checkStato(modulo.Id)){
      
      Integer i = 0;
      Boolean found = false;
      for (Z_Ordine__c curr :linkedOrder) {
        if (String.valueOf(curr.Id).substring(0,15) == toUnlink.substring(0,15)) {
          found = true;
          break;
        }
        i++;
      }
      if (found) {
        try{
        Z_Ordine__c ord = [select id,Z_ModuloIntervento__c 
                   from Z_Ordine__c 
                   where id= :linkedOrder.get(i).Id and Z_ModuloIntervento__c= :modulo.Id
                   for update];
        ord.Z_ModuloIntervento__c = null;
        update ord;
        }catch(Exception e){system.debug('$$$ errore '+e);}
        //linkedOrder.get(i).Z_ModuloIntervento__c = null;
        //update linkedOrder.get(i);
      }
      reload();
      //Pagereference pageM = new Pagereference('/' + modulo.Id);
      //return pageM;
    }
  }
  
  public Pagereference closePage()
  {
    return new Pagereference('/' + modulo.Id);
  }
  
  //Carica nelle due liste gli ordini associati e che risultano da associare al modulo intervento
  private void reload()
  {
    			   
    linkedOrder = [SELECT Id, Z_ModuloIntervento__c, Z_CodiceCentro__c, Z_CodiceMagazzino__c, Z_Data__c, 
    					 Z_DataBollaCliente__c, Z_NumBollaCliente__c, Z_NumOrdine__c 
    			   FROM Z_Ordine__c WHERE Z_ModuloIntervento__c =:modulo.Id];
    			   
   	//22/05/2012:ABorsani: modificato controllo sullo stato dell'ordine
    unlinkedOrd = [SELECT Id, Z_ModuloIntervento__c, Z_CodiceCentro__c, Z_CodiceMagazzino__c, Z_Data__c, 
    					Z_DataBollaCliente__c, Z_NumBollaCliente__c, Z_NumOrdine__c 
    			   FROM Z_Ordine__c WHERE Z_ModuloIntervento__c = null AND RecordTypeID =:rt.Id 
    			   		AND Z_Stato__c IN  (:Cost.ORD_STAGE_APPROV_REND,:Cost.ORD_STAGE_APPROVATO) 
    			   		AND Z_CAT__c =:modulo.Z_CAT__c];

  }
}