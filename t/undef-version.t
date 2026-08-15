#!/usr/bin/env perl
use strict;
use warnings;
use Test::More;
use Dist::CheckConflicts ();

{
    package Foo::NoVersion;
}
$INC{'Foo/NoVersion.pm'} = __FILE__;

{
    package Foo::ConflictsNoVersion;
    Dist::CheckConflicts->import(
        -conflicts => {
            'Foo::NoVersion' => 0.01,
        },
    );
}

{
    my $warning = '';
    local $SIG{__WARN__} = sub { $warning .= $_[0] };
    my @conflicts = Foo::ConflictsNoVersion->calculate_conflicts;

    is($warning, '', 'an undefined module version does not emit an internal warning');
    is(scalar @conflicts, 1, 'a module with an undefined version is a conflict');
    is($conflicts[0]{installed}, 'unknown', 'undefined version is reported as unknown');
}

{
    my $warning = '';
    local $SIG{__WARN__} = sub { $warning .= $_[0] };

    package Foo::RuntimeConflictsNoVersion;
    Dist::CheckConflicts->import(
        -conflicts => {
            'Foo::NoVersion' => 0.01,
        },
        ':runtime',
    );

    package main;
    unlike($warning, qr/uninitialized/i, 'runtime check does not emit an uninitialized warning');
    like($warning, qr/Foo::NoVersion is version unknown/, 'runtime check reports the unknown version');
}

done_testing;
