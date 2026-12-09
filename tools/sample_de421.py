import argparse
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

import jplephem
import numpy as np
from jplephem.spk import SPK


def sample(kernel, target, epochs):
    segments = {199: [(0, 1), (1, 199)], 299: [(0, 2), (2, 299)],
                399: [(0, 3), (3, 399)], 301: [(0, 3), (3, 301)],
                499: [(0, 4), (4, 499)]}.get(target, [(0, target)])
    position, velocity = kernel[0, 10].compute_and_differentiate(epochs)
    position, velocity = -position, -velocity
    for segment in segments:
        offset, rate = kernel[segment].compute_and_differentiate(epochs)
        position += offset
        velocity += rate
    obliquity = np.deg2rad(84381.448 / 3600)
    rotation = np.array([[1, 0, 0], [0, np.cos(obliquity), np.sin(obliquity)],
                         [0, -np.sin(obliquity), np.cos(obliquity)]])
    return np.column_stack((epochs, (rotation @ position).T, (rotation @ velocity).T / 86400))


def main():
    parser = argparse.ArgumentParser(description='Sample a local JPL DE421 SPK into OrbitLab fixtures.')
    parser.add_argument('kernel', type=Path)
    parser.add_argument('out', type=Path)
    arguments = parser.parse_args()
    arguments.out.mkdir(parents=True, exist_ok=True)
    requests = {'earth': (399, 4), 'mars': (499, 4), 'earth_reference': (399, 2),
                'mars_reference': (499, 2), 'mercury': (199, 0), 'venus': (299, 0),
                'moon': (301, 0), 'jupiter_barycenter': (5, 0), 'saturn_barycenter': (6, 0),
                'uranus_barycenter': (7, 0), 'neptune_barycenter': (8, 0)}
    kernel = SPK.open(str(arguments.kernel))
    outputs = {}
    try:
        for name, (target, step) in requests.items():
            start = 2459001.5 + (2 if name.endswith('_reference') else 0)
            stride = 4 if name.endswith('_reference') else step
            epochs = np.arange(start, 2459620, stride) if step else np.array([start])
            output = arguments.out / f'{name}.csv'
            np.savetxt(output, sample(kernel, target, epochs), delimiter=',', fmt='%.16g',
                       header='jd_tdb,x_km,y_km,z_km,vx_km_s,vy_km_s,vz_km_s', comments='')
            outputs[output.name] = {'target': target, 'dates_jd_tdb': [float(epochs[0]), float(epochs[-1])],
                                    'step_days': stride, 'sha256': hashlib.sha256(output.read_bytes()).hexdigest()}
    finally:
        kernel.close()
    metadata = {'source': 'NASA/JPL DE421, via skyfield-data 7.0.0',
                'source_url': 'https://naif.jpl.nasa.gov/pub/naif/generic_kernels/spk/planets/a_old_versions/de421.bsp',
                'kernel_sha256': hashlib.sha256(arguments.kernel.read_bytes()).hexdigest(),
                'generated_utc': datetime.now(timezone.utc).isoformat(timespec='seconds'),
                'jplephem': jplephem.__version__, 'center': 'Sun (10)',
                'frame': 'Ecliptic J2000, obliquity 84381.448 arcsec', 'time_scale': 'TDB',
                'units': 'km and km/s', 'files': outputs}
    (arguments.out / 'de421.json').write_text(json.dumps(metadata, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
