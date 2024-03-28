global class Schedule_UnlockCampaignMembers implements Schedulable
{
	global void execute(SchedulableContext sc) 
	{
      Batch_UnlockCampaignMembers b = new Batch_UnlockCampaignMembers(); 
      database.executebatch(b);
	}
}