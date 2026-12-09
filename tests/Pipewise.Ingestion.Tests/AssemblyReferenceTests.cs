namespace Pipewise.Ingestion.Tests;

public class AssemblyReferenceTests
{
    [Fact]
    public void AssemblyHasExpectedName()
    {
        Assert.Equal("Pipewise.Ingestion", Pipewise.Ingestion.AssemblyReference.Assembly.GetName().Name);
    }
}
