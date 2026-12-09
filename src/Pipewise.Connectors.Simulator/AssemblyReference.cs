using System.Reflection;

namespace Pipewise.Connectors.Simulator;

/// <summary>
/// Marker type giving tests and architecture rules a reference to this assembly.
/// </summary>
public static class AssemblyReference
{
    public static readonly Assembly Assembly = typeof(AssemblyReference).Assembly;
}
